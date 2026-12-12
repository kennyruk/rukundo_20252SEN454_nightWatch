# Rukundo Kenny | 20252SEN454 | Group D | Night Watch
"""One local entry point for Oracle XE setup, coursework, verification and the Python app."""
import argparse
import getpass
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

from innovation.oracle import (ROOT,PDB,OWNER,EMPLOYEE,READER,DatabaseError,
                               Live,check_password,sqlplus)
from innovation.server import serve
from innovation.snapshot import Preview,verify

IDENTITY = """select sys_context('USERENV','CON_NAME') as pdb_name,
sys_context('USERENV','SESSION_USER') as connected_as, systimestamp as captured_at from dual;
"""
GUARD = f"""begin
  if sys_context('USERENV','CON_NAME') <> '{PDB.upper()}' or user <> 'KENNY_ADMIN' then
    raise_application_error(-20005,'Wrong project schema or PDB.');
  end if;
end;
/
"""
DML='database/dml/'
DDL='database/ddl/'
SETUP='database/setup/'
TR='plsql/triggers/'
CHECK='@tests/00_check_compilation.sql'
RESULTS='tests/results/'


def read(path):
    return (ROOT/path).read_text(encoding='utf8')


def ask(label):
    while True:
        try:
            return check_password(getpass.getpass(label+': '))
        except ValueError as problem:
            print(problem)


def include(pattern):
    paths=sorted(ROOT.glob(pattern))
    if not paths:
        raise FileNotFoundError(pattern)
    return '\n'.join('@'+p.relative_to(ROOT).as_posix() for p in paths)


def block(cmd,log,*secrets,timeout=300):
    return sqlplus('sys',None,cmd,log=log,timeout=timeout,secrets=secrets)


def local_instance():
    info=sqlplus('sys',None,"""select name||'|'||log_mode||'|'||open_mode from v$database;
select name from v$datafile where file#=1 and con_id=1;""").splitlines()
    if len(info)!=2 or not info[0].startswith('XE|') or not info[0].endswith('|READ WRITE'):
        raise DatabaseError('Expected the local XE CDB to be open READ WRITE. Start OracleServiceXE.')
    parent=Path(info[1].strip()).parent
    if not parent.is_absolute() or any(c in str(parent) for c in ('"',"'","\n","&")):
        raise DatabaseError('Could not safely identify the local XE data directory.')
    return info[0].split('|')[1],parent


def setup(admin):
    mode,parent=local_instance()
    print('Local XE archive mode:',mode)
    if mode=='NOARCHIVELOG':
        print('Phase III requires ARCHIVELOG on a personal XE instance. This restarts the entire CDB,')
        print('disconnects all users and consumes disk space for archives. Back up XE first.')
        if input('Only on a private, backed-up lab PC, type ENABLE XE to proceed. Enter skips it: ').strip()=='ENABLE XE':
            destination=parent/'nightwatch_archive'
            destination.mkdir(exist_ok=True)
            block(read(SETUP+'04_local_enable_archivelog.sql').replace('&archive_dir',str(destination)),
                  RESULTS+'archive.log',timeout=600)
            if local_instance()[0]!='ARCHIVELOG':
                raise DatabaseError('Could not verify ARCHIVELOG. Review the local XE startup log.')
        else:
            print('PENDING: CDB archive mode was left unchanged.')
    stage=parent/'nightwatch_import'
    stage.mkdir(exist_ok=True)
    for key in ('catalogue.csv','approach.csv'):
        shutil.copyfile(ROOT/'data/staging'/key,stage/key)
    # SQL*Plus substitution stays off. Only safe lab characters and a checked local path are inserted.
    ddl=read(SETUP+'01_create_pdb.sql').replace('&admin_password',admin)
    block(ddl+'\n@database/setup/02_create_user.sql\n@database/setup/03_tablespaces.sql\n'+
          read(SETUP+'07_stage_directory.sql').replace('&stage_dir',str(stage))+
          '\n@database/setup/04_archive_log.sql\n@database/setup/05_verify.sql',
          RESULTS+'phase3.log',admin,timeout=600)
    try:
        block(f'alter session set container={PDB};\n@database/setup/06_em_express.sql',
              RESULTS+'em.log')
    except DatabaseError as exc:
        print('EM Express unavailable. Use SQL Developer > View > DBA for the required evidence.',exc)
    for i in range(10):
        try:
            sqlplus(OWNER,admin,GUARD+IDENTITY+'@database/setup/05_verify.sql',log=RESULTS+'owner_setup.log')
            return
        except DatabaseError as exc:
            if not any(x in str(exc) for x in ('ORA-12514','ORA-12528')) or i==9:
                raise
            time.sleep(2)


def inventory(admin):
    results=sqlplus(OWNER,admin,GUARD+"""
select object_name from user_objects where object_type in ('TABLE','SEQUENCE','INDEX','TYPE','TRIGGER')
union select constraint_name from user_constraints
union select username from dba_users where username in ('NW_EMPLOYEE_TEST','NW_READER_TEST')
union select role from dba_roles where role in ('NW_EMPLOYEE','NW_READER');""")
    return set(results.upper().split())


def remaining(source,existing):
    """Filter only named DDL in the supplied project scripts. No DROP or TRUNCATE."""
    pat=r'^(?:CREATE (?:TABLE|SEQUENCE|INDEX|ROLE|USER)|ALTER TABLE \w+ ADD CONSTRAINT)\s+(\w+)\b[^;]*;'
    return re.sub(pat,lambda m:'prompt Keeping '+m[1] if m[1].upper() in existing else m[0],source,flags=re.M|re.I)


def load_schema(admin,employee,reader):
    def owner(script,name,*secrets):
        return sqlplus(OWNER,admin,GUARD+IDENTITY+script,log=RESULTS+name+'.log',secrets=secrets,timeout=600)
    known=inventory(admin)
    print('[2/6] Checking the schema and loading both datasets...')
    if 'ASTEROID' in known and 'NW_ALERT_SEQ' not in known:
        raise DatabaseError('Existing ASTEROID table does not match Night Watch. No data was removed.')
    objects=remaining(read(DDL+'01_create_tables.sql')+'\n'+read(DDL+'02_constraints.sql'),known)
    owner(objects,'tables')
    # Both raw staging tables can be resumed independently after an interrupted first load.
    source=remaining(read(DML+'05_staging_load.sql'),known)
    for key,target in [('catalogue',22895),('approach',7747)]:
        if 'STG_'+key.upper() in known:
            count=int(sqlplus(OWNER,admin,GUARD+'select count(*) from stg_'+key+';'))
            if count==target:
                source=source.replace('INSERT INTO stg_'+key+' SELECT * FROM ext_'+key+';','')
            elif count!=0:
                raise DatabaseError('Unexpected staging count. Inspect STG_'+key.upper()+' before resuming.')
    owner(source+'\n@database/dml/06_clean.sql','staging')
    populated=int(sqlplus(OWNER,admin,GUARD+"""select (select count(*) from asteroid)+
        (select count(*) from close_approach)+(select count(*) from risk_rule) from dual;"""))
    if not populated:
        owner('@database/dml/07_load_tables.sql','first_load')
    else:
        owner('@database/tests/10_validation.sql','repeat_load_check')
    if 'IDX_CLOSE_APPROACH_DISTANCE' not in known:
        owner(remaining(read(DDL+'03_indexes.sql'),known),'index_plans')
    elif not {'IDX_CLOSE_APPROACH_DES_DATE','IDX_ALERT_SEVERITY'} <= known:
        owner(remaining(read(DDL+'03_indexes.sql'),known),'remaining_indexes')
    owner('@database/ddl/04_views.sql','views')
    print('[3/6] Compiling the PL/SQL objects, triggers and access rules...')
    scripts=[include('plsql/functions/*.sql')]
    if 'NW_APPROACH_IDS' not in known:
        scripts.append('@plsql/packages/00_nw_approach_ids.sql')
    scripts.extend([include('plsql/packages/0[45]*.sql'),include('plsql/procedures/0[678]*.sql')])
    # Enabling triggers happens after initial seed. A restart never reseeds into a live schema.
    if 'TRG_ALERT_POLICY' not in known:
        scripts.append('@plsql/procedures/09_seed_alerts.sql')
    source=remaining(read(TR+'01_audit_tables.sql'),known)
    if 'HOLIDAYS' in known:
        source=re.sub(r"^INSERT INTO holidays.*?VALUES \(DATE '([0-9-]+)', (.+)\);",
                      lambda m: "INSERT INTO holidays SELECT DATE '"+m[1]+"', "+m[2]+
                      " FROM dual WHERE NOT EXISTS (SELECT 1 FROM holidays WHERE holiday_date=DATE '"+m[1]+"');",
                      source,flags=re.M)
    scripts.extend([source,include(TR+'0[2345]*.sql'),CHECK])
    owner('\n'.join(scripts),'programs')
    accounts=remaining(read(TR+'06_access_control.sql'),known)
    accounts=accounts.replace('&employee_password',employee).replace('&reader_password',reader)
    owner(accounts+'\n@innovation/sql/01_dashboard.sql\n@plsql/jobs/01_pr_nightly_monitor.sql\n'+
          CHECK+'\n@plsql/jobs/02_schedule.sql','installation',employee,reader)


def run_tests(admin,employee,reader):
    print('[4/6] Running owner, employee, reader, audit and innovation checks...')
    sqlplus(OWNER,admin,GUARD+'@tests/05_run_owner_tests.sql',log=RESULTS+'suite.log',timeout=600)
    sqlplus(EMPLOYEE,employee,'@tests/04_employee_role.sql',log=RESULTS+'employee.log')
    sqlplus(READER,reader,'@tests/03_reader_privileges.sql',log=RESULTS+'reader.log')
    sqlplus(OWNER,admin,GUARD+IDENTITY+'@queries/audit_log.sql\n@tests/06_innovation.sql',
            log=RESULTS+'audit_and_job.log')
    print('Owner, employee, reader and job assertions passed. See tests/results/.')


def traces(admin):
    from tools.format_traces import main as format_traces
    # Keep old evidence separate if the new measurement is interrupted.
    previous=[p for p in (ROOT/'trace').iterdir() if p.name in
              ('comparison.md','row_tkprof.txt','bulk_tkprof.txt','row_trace_path.txt','bulk_trace_path.txt')]
    if previous:
        from datetime import datetime
        archive=ROOT/'trace'/'previous'/datetime.now().strftime('%Y%m%d-%H%M%S-%f')
        archive.mkdir(parents=True)
        for item in previous:
            item.rename(archive/item.name)
    for key,name in [('row','01_row'),('bulk','02_bulk')]:
        dest=ROOT/'trace'/(key+'_trace_path.txt')
        if dest.exists():
            dest.unlink()
        text=sqlplus(OWNER,admin,GUARD+IDENTITY+'@trace/'+name+'.sql',log=RESULTS+key+'_trace.log')
        if 'rolled back 100 alerts' not in text:
            raise DatabaseError('Trace needs 100 open alerts. Verify both populations before comparing.')
    format_traces()


def live(employee,browser):
    app=Live(employee)
    data=app.snapshot()
    print('Oracle confirmed',data['health']['pdb'],data['health']['operator'],len(data['events']),'encounters.')
    serve(app,browser)


def main():
    os.chdir(ROOT)
    if sys.version_info<(3,9):
        raise SystemExit('Use Python 3.9 or later.')
    default_bin=Path(r'C:\app\user\product\21c\dbhomeXE\bin')
    home=Path(os.environ['NW_ORACLE_BIN']) if os.getenv('NW_ORACLE_BIN') else default_bin
    if (home/'sqlplus.exe').is_file():
        os.environ['PATH']=str(home)+os.pathsep+os.environ['PATH']
        os.environ['ORACLE_HOME']=str(home.parent)
    options={'1':'all','2':'app','3':'preview','4':'report','5':'check','6':'traces'}
    parser=argparse.ArgumentParser()
    parser.add_argument('mode',nargs='?',choices=options.values())
    parser.add_argument('--no-browser',action='store_true')
    args=parser.parse_args()
    mode=args.mode
    if not mode:
        print('NIGHT WATCH   /   Rukundo Kenny   /   20252SEN454   /   Group D')
        print('1  Build, test, trace and open Oracle (default)\n2  Open an installed Oracle app')
        print('3  Preview the CSVs without Oracle\n4  Rebuild report with screenshots')
        print('5  Check package offline\n6  Repeat SQL Trace and rebuild report')
        mode=options.get(input('Select [1]: ').strip() or '1')
        if not mode:
            raise ValueError('Choose an option from 1 to 6.')
    if mode=='check':
        return subprocess.call([sys.executable,'-m','unittest','discover','-s','tests','-v'])
    if mode=='preview':
        serve(Preview(),not args.no_browser)
        return
    from tools.make_report import main as report
    if mode=='report':
        report()
        return
    if not shutil.which('sqlplus'):
        raise DatabaseError('SQL*Plus is missing. Use option 3 to preview or set NW_ORACLE_BIN to the XE bin folder.')
    if mode=='app':
        return live(ask('NW_EMPLOYEE_TEST password'),not args.no_browser)
    admin=ask('KENNY_ADMIN password (existing or for a new lab PDB)')
    if mode=='traces':
        traces(admin)
        report()
        return
    print('[1/6] Verifying data and preparing your local XE project PDB...')
    verify(False)
    setup(admin)
    known=inventory(admin)
    def credential(name):
        return ask(('Existing ' if name.upper() in known else 'Choose and remember a new ')+name.upper()+' password')
    employee=credential(EMPLOYEE)
    reader=credential(READER)
    if len({employee,reader,admin})<3:
        raise ValueError('Use distinct credentials for the three lab accounts.')
    load_schema(admin,employee,reader)
    run_tests(admin,employee,reader)
    print('[5/6] Recording two Oracle traces and preparing the report...')
    try:
        traces(admin)
    except (DatabaseError,OSError,ValueError,subprocess.SubprocessError,SystemExit) as e:
        print('PENDING: SQL Trace or TKPROF failed. Correct the issue, then use option 6.',e)
    try:
        report()
    except (OSError,ValueError,subprocess.SubprocessError) as e:
        print('PENDING: report refresh failed. Close the PDF and use option 4.',e)
    print('[6/6] Opening the employee dashboard. Add your own screenshots and feedback, then use option 4.')
    live(employee,not args.no_browser)


if __name__=='__main__':
    try:
        sys.exit(main())
    except KeyboardInterrupt:
        print('Stopped.')
    except (DatabaseError, OSError,ValueError,EOFError,subprocess.SubprocessError) as exc:
        print('Night Watch stopped:',exc)
        sys.exit(1)

