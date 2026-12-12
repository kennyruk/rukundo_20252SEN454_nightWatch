# Rukundo Kenny | 20252SEN454 | Group D | Night Watch
"""SQL*Plus adapter. Passwords enter through a pipe and never appear in process arguments."""
import datetime as dt
import decimal
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import threading

ROOT = Path(__file__).resolve().parents[1]
PDB = 'd_20252sen454_kenny_nwatch_db'
OWNER = 'kenny_admin'
EMPLOYEE = 'nw_employee_test'
READER = 'nw_reader_test'
SERVICE = '//localhost:1521/' + PDB
BASE = """whenever oserror exit failure rollback
whenever sqlerror exit failure rollback
set echo off
set verify off
set define off
set sqlblanklines on
set feedback off
set heading off
set pagesize 0
set linesize 32767
set trimspool on
set trimout on
set tab off
set serveroutput on size unlimited
set arraysize 200
set recsep off
"""
STAMP = 'NW_COMPLETE_454'
PROBLEM = re.compile(r'^\s*(?:SP2-|TNS-|LRM-|ORA-\d+:)', re.M)


class DatabaseError(RuntimeError):
    pass


def check_password(value):
    # Limited to this lab's credentials so substitution variables stay on a single line.
    if not re.fullmatch(r'[a-zA-Z0-9_#$!@.%-]{1,30}',value):
        raise ValueError('Use 1-30 letters, digits or _ # $ ! @ . % - for this local lab.')
    return value


def sqlplus(user, password, script, *, log=None, timeout=240, stdout=False, secrets=()):
    tool = shutil.which('sqlplus')
    if not tool:
        raise DatabaseError('SQL*Plus missing. Add the XE database bin folder to PATH.')
    if user == 'sys':
        login = '/ as sysdba'
    elif user in (OWNER,EMPLOYEE,READER):
        login = f'{user}/"{check_password(password)}"@{SERVICE}'
    else:
        raise ValueError('Unexpected connection.')
    settings = ('set pagesize 100\nset linesize 210\nset heading on\nset feedback on\n'
                'column pdb_name format a32\ncolumn connected_as format a25\n') if log else ''
    text = (BASE.split('set serveroutput')[0] + 'connect ' + login + '\n' + BASE + settings +
            "alter session set nls_numeric_characters='.,';\n" +
            script + '\nset termout on\nprompt ' + STAMP + '\nexit success rollback\n')
    env = dict(os.environ, NLS_LANG='AMERICAN_AMERICA.AL32UTF8', ORACLE_SID='XE')
    # Never inherit a remote database target for the local administrative connection.
    for key in ('LOCAL','TWO_TASK','SQLPATH'):
        env.pop(key,None)
    try:
        p = subprocess.run([tool,'-s','-L','/nolog'], cwd=ROOT, input=text.encode('utf-8'),
                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT, env=env,timeout=timeout)
    except subprocess.TimeoutExpired:
        raise DatabaseError('SQL*Plus timed out. Check XE, the listener and the project service.') from None
    output = p.stdout.decode('utf-8','replace').replace('\r','').strip()
    ok = output.endswith(STAMP)
    if ok:
        output = output[:-len(STAMP)].strip()
    failed = p.returncode or not ok or re.search(r"(?m)^\s*SP2-",output)
    if log or failed:
        for word in [password,*secrets]:
            if word:
                output = output.replace('"'+word+'"','"[hidden]"')
                if len(word) >= 7 and failed:
                    output = output.replace(word,'[hidden]')
        output = re.sub(r'(?im)^.*(?:identified by|^connect |^define .*password).*$',
                        '[credential statement omitted]',output)
    if log:
        dest=ROOT/log
        dest.parent.mkdir(parents=True,exist_ok=True)
        dest.write_text(output+'\n',encoding='utf-8')
    if failed:
        match = PROBLEM.search(output)
        detail = output[match.start():][:1100] if match else output[-1000:]
        raise DatabaseError((detail or 'SQL*Plus did not reach its completion marker.') +
                            ('\nSee '+str(log) if log else ''))
    if stdout:
        print(output)
    return output


def bind_text(key, value):
    if key not in ('event_id','designation','when_text','au_text','alert_key'):
        raise ValueError('Unknown bind.')
    # Hex protects line boundaries and SQL*Plus commands. Decode into a bind in Oracle.
    payload=value.encode('utf-8').hex()
    return (f'variable {key} varchar2(512)\n'
            f"begin :{key} := utl_i18n.raw_to_char(hextoraw('{payload}'),'AL32UTF8'); end;\n/\n")


def entry(values):
    if not isinstance(values,dict) or not all(isinstance(values.get(k),str) for k in ('id','des','utc','au')):
        raise ValueError('Complete all fields.')
    eid,des,utc,au=(values[k].strip() for k in ('id','des','utc','au'))
    if not (1<=len(eid)<=110 and 1<=len(des)<=64) or not (eid+des).isprintable():
        raise ValueError('Use a printable ID (up to 110 characters) and designation (up to 64).')
    if not re.fullmatch(r'[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}(:[0-9]{2})?',utc):
        raise ValueError('Enter an ISO date and time.')
    try:
        utc=dt.datetime.fromisoformat(utc).isoformat(timespec='seconds')
    except ValueError:
        raise ValueError('Invalid calendar date.') from None
    if not re.fullmatch(r'[0-9]{1,9}(?:\.[0-9]{1,26})?',au) or not decimal.Decimal(au).is_finite():
        raise ValueError('Use a nonnegative distance in AU with a decimal point if needed.')
    return dict(event_id=eid,designation=des,when_text=utc,au_text=au)


class Live:
    mode='oracle'

    def __init__(self,password):
        self._password=check_password(password)
        self.lock=threading.Lock()

    def execute(self,file,bindings=None):
        sql=''.join(bind_text(k,v) for k,v in (bindings or {}).items())
        with self.lock:
            output=sqlplus(EMPLOYEE,self._password,sql+'@innovation/sql/'+file,timeout=90)
        return [json.loads(s) for s in output.splitlines() if s.strip()]

    def snapshot(self):
        rows=self.execute('02_snapshot.sql')
        if not rows or rows[0].get('pdb','').lower()!=PDB or rows[0]['operator'].lower()!=EMPLOYEE:
            raise DatabaseError('The PDB or application login does not match Night Watch.')
        return dict(mode=self.mode,health=rows[0],events=[x for x in rows if x['type']=='event'],
                    audit=[x for x in rows if x['type']=='audit'])

    def write(self,action,values):
        if action=='record':
            return self.execute('03_record.sql',entry(values))[0]
        if action=='acknowledge':
            ident=str(values.get('id',''))
            if not re.fullmatch(r'[1-9][0-9]{0,24}',ident):
                raise ValueError('Invalid alert number.')
            return self.execute('04_acknowledge.sql',{'alert_key':ident})[0]
        raise ValueError('Unknown action.')
