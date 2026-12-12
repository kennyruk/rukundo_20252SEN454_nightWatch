# Rukundo Kenny | 20252SEN454 | Group D | Night Watch
"""Offline checks. Never treat them as PL/SQL execution evidence."""
import datetime
import http.client
import json
import re
import threading
import unittest
from pathlib import Path
from unittest.mock import patch
from types import SimpleNamespace
from xml.etree import ElementTree
from innovation.oracle import ROOT,Live,bind_text,entry,DatabaseError,sqlplus,EMPLOYEE,STAMP,PDB
from innovation.snapshot import Preview,records,verify
from innovation.server import make_server,ROUTES
from tools.format_traces import get_counts
import run


class Files(unittest.TestCase):
    def test_hashes(self):
        verify(full=True)

    def test_shapes_and_keys(self):
        cat=list(records('catalogue.csv'))
        approaches=list(records('approach.csv'))
        self.assertEqual(len(cat),22895)
        self.assertEqual({len(x) for x in cat},{45})
        self.assertEqual({len(x) for x in approaches},{14})
        names={r[3] for r in cat}
        self.assertEqual(len(names),len(cat))
        self.assertEqual(len({x[0] for x in cat}),len(cat))
        self.assertEqual(len({x[0] for x in approaches}),7747)
        self.assertEqual(len({x[1] for x in approaches}),6142)
        self.assertEqual(sum(x[1] in names for x in approaches),3231)
        self.assertTrue(all(datetime.datetime.strptime(x[3],'%Y-%m-%dT%H:%M:%SZ') for x in approaches))

    def test_projection(self):
        data=Preview().snapshot()
        self.assertEqual(data['health']['objects'],26503)
        self.assertEqual(len(data['events']),7747)
        self.assertEqual([sum(x['level']==level for x in data['events']) for level in ('HIGH','WATCH',None)],
                         [1354,2260,4133])
        self.assertTrue(all(x['aid'] is None for x in data['events']))
        self.assertEqual([x['level'] for x in data['events'] if x['id']=='69230|1942-04-26'],['WATCH'])

    def test_physical_model_and_field_map(self):
        ddl=run.read('database/ddl/01_create_tables.sql')+'\n'+run.read('plsql/triggers/01_audit_tables.sql')
        tables={}
        for name,cols in re.findall(r'CREATE TABLE (\w+) \((.*?)\n\) TABLESPACE',ddl,re.S):
            tables[name.lower()]={line.strip().split()[0].lower() for line in cols.splitlines()
                if line.strip() and not line.strip().upper().startswith('CONSTRAINT')}
        diagram=ElementTree.parse(ROOT/'docs/design/erd.drawio')
        self.assertEqual({x.get('id') for x in diagram.findall('.//mxCell[@vertex="1"]')}-{'title'},set(tables))
        self.assertEqual(len(tables),9)
        self.assertEqual(len(diagram.findall('.//mxCell[@edge="1"]')),6)
        for name,fields in tables.items():
            for f in fields:
                self.assertIn(f,diagram.find('.//mxCell[@id="'+name+'"]').get('value').lower())
        mapping=re.findall(r'^\| (Catalogue|Approach) \| (\w+) \| (\w+)\.(\w+)(?: / \w+\.\w+)? \|',run.read('docs/design/normalization.md'),re.M)
        self.assertEqual(len(mapping),59)
        for _,_,table,col in mapping:
            self.assertIn(col.lower(),tables[table.lower()])

    def test_launcher_scripts(self):
        for installed in [False,True]:
            known=set()
            calls=[]
            if installed:
                for file in ROOT.rglob('*.sql'):
                    known.update(x.upper() for x in re.findall(
                        r'(?im)^(?:create (?:or replace )?(?:table|index|sequence|user|role|type|trigger)|alter table \w+ add constraint) (\w+)',file.read_text(encoding='utf8')))
            def fake(user,password,command,**options):
                if 'select count(*) from stg_catalogue;' in command:return '22895'
                if 'select count(*) from stg_approach;' in command:return '7747'
                if 'select count(*) from risk_rule)' in command:return '34252' if installed else '0'
                calls.append(command)
                return ''
            with patch.object(run,'inventory',return_value=known),patch.object(run,'sqlplus',side_effect=fake),patch('builtins.print'):
                run.load_schema('A','B','C')
            text='\n'.join(calls)
            self.assertNotIn('&employee_password',text)
            self.assertEqual('@database/dml/07_load_tables.sql' in text,not installed)
            self.assertEqual('CREATE USER nw_employee_test' in text,not installed)
            self.assertEqual('@plsql/procedures/09_seed_alerts.sql' in text,not installed)
            self.assertEqual('INSERT INTO stg_approach SELECT' in text,not installed)
            self.assertEqual('CREATE TABLE asteroid (' in text,not installed)
            self.assertIn('@plsql/jobs/02_schedule.sql',text)
            self.assertIn('night_watch_pkg_body.sql',text)
            for target in re.findall(r'^@([^@\s]\S*)',text,re.M):
                self.assertTrue((ROOT/target).is_file(),target)

    def test_extracted_catalogue_csv_input(self):
        import csv
        import tempfile
        from tools.prepare_data import CATALOGUE,APPROACH,prepare
        with tempfile.TemporaryDirectory() as folder:
            folder=Path(folder)
            catalogue=folder/'dataset.csv';approach=folder/'approach.csv';output=folder/'staging'
            cat=['']*len(CATALOGUE)
            cat[0]='id1';cat[1]='spk1';cat[2]='(123)';cat[3]='123';cat[6]='Y';cat[9]='1.0'
            ap=['']*len(APPROACH)
            ap[0]='123|2020-01-01';ap[1]='123';ap[3]='2020-01-01T00:00:00Z';ap[4]='0.01'
            with catalogue.open('w',newline='',encoding='utf8') as f:
                w=csv.writer(f);w.writerow(CATALOGUE);w.writerow(cat)
            with approach.open('w',newline='',encoding='utf8') as f:
                w=csv.writer(f);w.writerow(APPROACH);w.writerow(ap)
            prepare(catalogue,approach,output)
            self.assertEqual(len((output/'catalogue.csv').read_text(encoding='utf-8').splitlines()),1)
            self.assertEqual(len((output/'approach.csv').read_text(encoding='utf-8').splitlines()),1)

    def test_distance_conversion_and_countdown(self):
        app=run.read('innovation/static/app.js')
        self.assertIn('149597870.7',app)
        self.assertIn('remaining',app)
        self.assertIn('source reports its time scale as TDB',app)
        self.assertIn('clearInterval(timerHandle)',app)

    def test_source_constraints(self):
        for cat in records('catalogue.csv'):
            self.assertTrue(cat[0] and cat[3] and cat[6] in ('','Y','N') and cat[7] in ('','Y','N'))
            self.assertTrue(not cat[9] or float(cat[9])>0)
            self.assertTrue(not cat[11] or float(cat[11])>=0)
        for ap in records('approach.csv'):
            self.assertTrue(ap[0] and ap[1] and float(ap[4])>=0 and float(ap[9])>=0)
            self.assertTrue(0<=float(ap[7])<=float(ap[8]))
            self.assertTrue(not ap[11] or float(ap[11])>0)

    def test_scripts(self):
        schedule=run.read('plsql/jobs/02_schedule.sql')
        self.assertIn("'store_output',TRUE",schedule)
        self.assertNotIn("'store_output','TRUE'",schedule)
        self.assertIn("IF l_enabled<>'TRUE' THEN",schedule)
        owner_suite=run.read('tests/05_run_owner_tests.sql')
        self.assertNotRegex(owner_suite,r'^@@',msg='SQL*Plus suite paths must resolve from the project root')
        for path in ROOT.rglob('*.sql'):
            source=path.read_text(encoding='utf8')
            self.assertIn('Rukundo Kenny | 20252SEN454 | Group D | Night Watch',source.splitlines()[0],path)
            for target in re.findall(r'^@@(\S+)',source,re.M):
                self.assertTrue((path.parent/target).is_file(),target)
            self.assertLess(max(map(len,source.splitlines())),2400)
        for file,_ in ROUTES.values():
            self.assertTrue((ROOT/'innovation/static'/file).is_file())
        self.assertEqual(len(list((ROOT/'plsql/triggers').glob('0[45]*.sql'))),7)
        self.assertEqual(len(list((ROOT/'plsql/analytics').glob('*.sql'))),4)
        self.assertIn('@database/tests/10_validation.sql',run.read('database/dml/07_load_tables.sql'))
        self.assertNotIn('@@../tests/10_validation.sql',run.read('database/dml/07_load_tables.sql'))

    def test_resume(self):
        ddl=run.read('database/ddl/01_create_tables.sql')
        script=run.remaining(ddl,{'ASTEROID','NW_ALERT_SEQ'})
        self.assertNotIn('CREATE TABLE asteroid (',script)
        self.assertIn('CREATE TABLE catalogue_object',script)
        self.assertNotIn('CREATE SEQUENCE nw_alert_seq',script)
        self.assertNotRegex(script,r'\b(DROP|TRUNCATE)\b')

    def test_trace_parser(self):
        example='SQL ID: example\nPlan Hash: 3\nUPDATE /* NW_TRACE_ROW */ ALERT\nParse 1 0.01 0.01\nExecute 100 0.03 0.04\nFetch 0 0.00 0.00\n'
        self.assertEqual(get_counts(example,'NW_TRACE_ROW')['Execute'],(100,.03,.04))
        unmarked=example.replace('/* NW_TRACE_ROW */ ALERT', "ALERT SET STATUS='ACKNOWLEDGED' WHERE ALERT_ID=:B1")
        self.assertEqual(get_counts(unmarked,'NW_TRACE_ROW')['Execute'],(100,.03,.04))
        with self.assertRaises(ValueError):
            get_counts(example,'NW_TRACE_BULK')


class Application(unittest.TestCase):
    def test_bind_transport(self):
        r=entry(dict(id="A'B",des="Hérmès & '",utc='2027-02-20T10:15',au='0.002'))
        self.assertEqual(r['when_text'],'2027-02-20T10:15:00')
        self.assertNotIn(r['designation'],bind_text('designation',r['designation']))
        with self.assertRaises(ValueError):
            entry(dict(id='x',des='a',utc='2026-02-29T10:00',au='0'))
        with self.assertRaises(ValueError):
            entry(dict(id='x',des='a',utc='2027-01-02T10:00',au='-1'))

    def test_client_contract(self):
        stub=Live('Temporary1')
        health={'type':'health','pdb':PDB.upper(),'operator':EMPLOYEE.upper()}
        with patch.object(stub,'execute',return_value=[health,{'type':'event'},{'type':'audit'}]):
            self.assertEqual(len(stub.snapshot()['audit']),1)
        with patch.object(stub,'execute',return_value=[{'state':'ACKNOWLEDGED'}]) as call:
            self.assertEqual(stub.write('acknowledge',{'id':24})['state'],'ACKNOWLEDGED')
            call.assert_called_once_with('04_acknowledge.sql',{'alert_key':'24'})
        with self.assertRaises(ValueError):
            stub.write('acknowledge',{'id':'1;'})
        with patch.object(stub,'execute',return_value=[dict(health,pdb='OTHER')]):
            with self.assertRaises(DatabaseError):
                stub.snapshot()

    def test_sqlplus_completion(self):
        with patch('innovation.oracle.shutil.which',return_value='sqlplus'),patch('innovation.oracle.subprocess.run') as call:
            call.return_value=SimpleNamespace(returncode=0,stdout=('hello\n'+STAMP+'\n').encode())
            self.assertEqual(sqlplus(EMPLOYEE,'TempPass1','prompt hello'),'hello')
            self.assertNotIn('TempPass1',' '.join(call.call_args.args[0]))
            for msg in [b'partial',('SP2-0310: missing file\n'+STAMP).encode()]:
                call.return_value=SimpleNamespace(returncode=0,stdout=msg)
                with self.assertRaises(DatabaseError):
                    sqlplus(EMPLOYEE,'TempPass1','prompt hello')

    def test_http_preview(self):
        with make_server(Preview()) as srv:
            thread=threading.Thread(target=srv.serve_forever,daemon=True)
            thread.start()
            try:
                def request(method,path,headers=None):
                    client=http.client.HTTPConnection(*srv.server_address,timeout=10)
                    client.request(method,path,headers=headers or {})
                    response=client.getresponse()
                    body=response.read()
                    client.close()
                    return response.status,body
                html=request('GET','/')[1].decode()
                key=re.search('nw-token" content="([^"]+)',html)[1]
                self.assertNotEqual(key,'__NW_TOKEN__')
                for route in ROUTES:
                    self.assertEqual(request('GET',route)[0],200)
                self.assertEqual(request('GET','/../run.py')[0],404)
                self.assertEqual(request('GET','/',{'Host':'wrong'})[0],403)
                self.assertEqual(request('POST','/api/record',{'X-Night-Watch':key})[0],403)
                self.assertEqual(len(json.loads(request('GET','/api/snapshot')[1])['events']),7747)
            finally:
                srv.shutdown()
                thread.join()

