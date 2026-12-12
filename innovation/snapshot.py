# Rukundo Kenny | 20252SEN454 | Group D | Night Watch
"""Offline CSV inspection and independent reconciliation. No database evidence is produced."""
import csv
import datetime as dt
import hashlib
from .oracle import ROOT


def ensure_catalogue(root=ROOT):
    """Restore the large prepared catalogue when GitHub checkout stores its pieces."""
    path = root/'data/staging/catalogue.csv'
    expected = None
    for line in (root/'data/SHA256SUMS').read_text().splitlines():
        digest, filename = line.split('  ')
        if filename == 'data/staging/catalogue.csv':
            expected = digest
            break
    if expected is None:
        raise ValueError('Catalogue checksum is missing from data/SHA256SUMS.')

    def matches(candidate):
        if not candidate.is_file():
            return False
        digest = hashlib.sha256()
        with candidate.open('rb') as source:
            for block in iter(lambda: source.read(1024*1024), b''):
                digest.update(block)
        return digest.hexdigest() == expected

    if matches(path):
        return path
    parts = sorted(path.parent.glob('catalogue.csv.part-*'))
    if not parts:
        raise FileNotFoundError('Prepared catalogue and its split files are missing.')
    temporary = path.with_suffix('.csv.tmp')
    digest = hashlib.sha256()
    with temporary.open('wb') as target:
        for part in parts:
            with part.open('rb') as source:
                for block in iter(lambda: source.read(1024*1024), b''):
                    digest.update(block)
                    target.write(block)
    if digest.hexdigest() != expected:
        temporary.unlink(missing_ok=True)
        raise ValueError('Prepared catalogue checksum failed after reassembly.')
    temporary.replace(path)
    return path


def verify(full=True):
    ensure_catalogue()
    for line in (ROOT/'data/SHA256SUMS').read_text().splitlines():
        expected,filename=line.split('  ')
        if not full and '/raw/' in filename:
            continue
        digest=hashlib.sha256()
        with (ROOT/filename).open('rb') as f:
            for block in iter(lambda:f.read(1024*1024),b''):
                digest.update(block)
        if digest.hexdigest()!=expected:
            raise ValueError('Unexpected bytes in '+filename+'. Extract a fresh copy.')


def records(name):
    if name == 'catalogue.csv':
        ensure_catalogue()
    with (ROOT/'data/staging'/name).open(newline='',encoding='utf8') as f:
        for row in csv.reader(f):
            yield [x.strip() for x in row]


class Preview:
    mode='preview'

    def snapshot(self):
        verify(False)
        cat={r[3]:(r[2],r[7],r[9],r[43]) for r in records('catalogue.csv')}
        events=[]
        for r in records('approach.csv'):
            name,pha,diam,orbit=cat.get(r[1],(r[2],None,None,None))
            au=float(r[4])
            level='HIGH' if au<=.002 else 'WATCH' if au<=.005 else None
            events.append(dict(id=r[0],des=r[1],name=name,utc=r[3][:-1],au=au,
                ld=round(au*149597870.7/384400,5),speed=float(r[9]),orbit=orbit,pha=pha,
                diam=float(diam or r[11]) if diam or r[11] else None,aid=None,level=level,state=None))
        total=len(set(cat)|{r['des'] for r in events})
        return dict(mode=self.mode,events=events,audit=[],health=dict(objects=total,high=.002,watch=.005,
            restriction='Preview only',time=dt.datetime.now(dt.timezone(dt.timedelta(hours=2))).strftime('%Y-%m-%d %H:%M:%S'),
            pdb='Local CSV files',operator='Read only'))
