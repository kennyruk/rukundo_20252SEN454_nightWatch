# Rukundo Kenny | 20252SEN454 | Group D | Night Watch
"""From project root run python -m tools.export_preview to make a self-contained CSV viewer."""
import json
from innovation.oracle import ROOT
from innovation.snapshot import Preview


def export():
    files=ROOT/'innovation/static'
    def read(name):
        return (files/name).read_text(encoding='utf8')
    html=read('index.html').replace('__NW_TOKEN__','')
    html=html[:html.index('<link rel="stylesheet"')]+ '<style>'+read('style.css')+'</style>'+html[html.index('</head>'):]
    app=read('app.js')
    payload=json.dumps(Preview().snapshot(),separators=(',',':')).replace('<',r'\u003c')
    script=app[:app.index('async function request')]+ 'const LOCAL='+payload+';\n'+"""
async function request(path){
  if(path!=='snapshot') throw Error('Read-only CSV preview.');
  return LOCAL;
}
"""+app[app.index('function reset()'):]
    html=html.replace('</body>','<script>'+script+'</script><script>'+read('sky.js')+'</script></body>')
    path=ROOT.parent/'Night-Watch-Preview.html'
    path.write_text(html,encoding='utf8')
    print(path)


if __name__=='__main__':
    export()
