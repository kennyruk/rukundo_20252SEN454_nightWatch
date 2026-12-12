# Rukundo Kenny | 20252SEN454 | Group D | Night Watch
"""A local single-user HTTP service. No shell, arbitrary SQL or filesystem route."""
import json
import secrets
import threading
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import urlsplit
from .oracle import DatabaseError,ROOT

STATIC = ROOT/'innovation/static'
ROUTES={'/sky.js':('sky.js','text/javascript'),'/':('index.html','text/html'),'/app.js':('app.js','text/javascript'),
        '/style.css':('style.css','text/css')}


def make_server(backend):
    token=secrets.token_urlsafe(32)
    class Handler(BaseHTTPRequestHandler):
        def log_message(self,*args):
            pass

        def reply(self,code,body,kind='application/json'):
            if kind=='application/json':
                body=json.dumps(body,ensure_ascii=False,separators=(',',':')).encode()
            self.send_response(code)
            self.send_header('Content-Type',kind+'; charset=utf-8')
            self.send_header('X-Content-Type-Options','nosniff')
            self.send_header('Cache-Control','no-store')
            self.send_header('Referrer-Policy','no-referrer')
            self.send_header('Content-Security-Policy',"default-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; frame-ancestors 'none'; base-uri 'none'; form-action 'none'")
            self.send_header('Content-Length',str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def valid(self):
            return self.headers.get('Host')==self.server.address and self.headers.get('Origin',self.server.url)==self.server.url

        def do_GET(self):
            if not self.valid():
                return self.reply(403,{'error':'Local access only.'})
            path=urlsplit(self.path).path
            if path in ROUTES:
                file,ctype=ROUTES[path]
                data=(STATIC/file).read_bytes().replace(b'__NW_TOKEN__',token.encode())
                return self.reply(200,data,ctype)
            if path=='/api/snapshot':
                return self.run_action('snapshot',{})
            self.reply(404,{'error':'Not found.'})

        def do_POST(self):
            if not self.valid() or not secrets.compare_digest(self.headers.get('X-Night-Watch','').encode(),token.encode()):
                return self.reply(403,{'error':'Reload this page to renew access.'})
            if self.path not in ('/api/record','/api/acknowledge') or backend.mode!='oracle':
                return self.reply(403,{'error':'Writes require a live Oracle connection.'})
            try:
                size=int(self.headers.get('Content-Length','0'))
                if not 0<size<=4096 or self.headers.get_content_type()!='application/json':
                    raise ValueError()
                values=json.loads(self.rfile.read(size))
                if not isinstance(values,dict):
                    raise ValueError()
            except (ValueError,TypeError):
                return self.reply(400,{'error':'Expected a small JSON object.'})
            self.run_action(self.path.split('/')[-1],values)

        def run_action(self,action,values):
            try:
                result=backend.snapshot() if action=='snapshot' else backend.write(action,values)
            except DatabaseError as exc:
                msg=str(exc).strip().splitlines()[0]
                if msg.startswith(('ORA-201','ORA-20200')):
                    return self.reply(409,{'error':msg})
                print('Oracle error:',exc)
                return self.reply(503,{'error':'Oracle did not confirm the operation. Check the console and refresh before retrying.'})
            except (json.JSONDecodeError,IndexError,KeyError):
                return self.reply(502,{'error':'Unexpected Oracle response. Refresh to verify the current state.'})
            except ValueError as exc:
                return self.reply(400,{'error':str(exc)})
            self.reply(200,result)

    srv=ThreadingHTTPServer(('127.0.0.1',0),Handler)
    srv.address='127.0.0.1:'+str(srv.server_port)
    srv.url='http://'+srv.address
    return srv


def serve(backend,browser=True):
    with make_server(backend) as srv:
        print(f'Night Watch ({backend.mode})  {srv.url}   Press Ctrl+C to stop.',flush=True)
        if browser:
            threading.Timer(.45,lambda:webbrowser.open(srv.url)).start()
        srv.serve_forever()
