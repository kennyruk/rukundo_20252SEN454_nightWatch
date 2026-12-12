# Rukundo Kenny | 20252SEN454 | Group D | Night Watch
"""Build the Phase VI PDF using only Python. Embed actual PNG/JPEG evidence when supplied."""
import re
import struct
import textwrap
import zlib
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
NAVY='0.06 0.13 0.23'
TEAL='0 0.37 0.36'
GRAY='0.27 0.35 0.46'
def stream(meta,content):
    return ('<< '+meta+' /Length '+str(len(content))+' >>\nstream\n').encode()+content+b'\nendstream'

def image_file(path):
    data=path.read_bytes()
    if data.startswith(b'\xff\xd8'):
        offset=2
        while offset<len(data):
            marker=data[offset+1]
            size=int.from_bytes(data[offset+2:offset+4],'big')
            if marker in (192,193,194):
                h,w,colors=struct.unpack('>HHB',data[offset+5:offset+10])
                if colors in (1,3):
                    return w,h,'/ColorSpace /Device'+('Gray' if colors==1 else 'RGB')+' /Filter /DCTDecode', data
                break
            offset+=size+2
    if data.startswith(b'\x89PNG'):
        w,h,bits,kind,_,_,interlace=struct.unpack('>IIBBBBB',data[16:29])
        if bits==8 and kind in (2,6) and not interlace and w*h<=40000000:
            pieces=[]; pos=8
            while pos<len(data):
                n=int.from_bytes(data[pos:pos+4],'big')
                if data[pos+4:pos+8]==b'IDAT':
                    pieces.append(data[pos+8:pos+8+n])
                pos+=n+12
            body=b''.join(pieces)
            if kind==6:
                # The common opaque RGBA snip uses the same PNG filter on each channel.
                # Dropping the fourth byte from each filtered pixel preserves RGB predictors.
                decoded=zlib.decompress(body)
                rows=bytearray()
                for y in range(h):
                    start=y*(4*w+1)
                    row=bytearray(decoded[start+1:start+1+w*4])
                    del row[3::4]
                    rows.append(decoded[start])
                    rows.extend(row)
                body=zlib.compress(rows)
            return w,h,f'/ColorSpace /DeviceRGB /Filter /FlateDecode /DecodeParms << /Predictor 15 /Colors 3 /BitsPerComponent 8 /Columns {w} >>', body
    raise ValueError('Save '+path.name+' as a standard RGB PNG or JPEG and retry.')

class PDF:
    def __init__(self):
        self.objects=[b'',b'']
        self.pages=[]
        for name in ('Helvetica','Helvetica-Bold','Courier'):
            self.add(f'<< /Type /Font /Subtype /Type1 /BaseFont /{name} /Encoding /WinAnsiEncoding >>'.encode())
    def add(self,blob):
        self.objects.append(blob)
        return len(self.objects)
    def text(self,y,message,size=11,font=1,x=49,color=NAVY):
        value=message.encode('cp1252','replace').hex()
        self.cmd.append(f'BT {color} rg /F{font} {size} Tf {x} {y} Td <{value}> Tj ET')
    def start(self,title):
        self.cmd=[];self.resource=''
        self.text(790,'NIGHT WATCH     /     PHASE VI                                       INSY 8311',10,3,color=TEAL)
        self.text(748,title,24,2)
        self.text(724,'Rukundo Kenny    /    20252SEN454    /    Group D    /    AUCA',10,1,color=GRAY)
        self.cmd.append(f'{TEAL} rg 49 707 497 1.3 re f')
        self.y=679
    def section(self,title,body):
        if self.y<110:
            self.end();self.start('Continued')
        self.text(self.y,title,13,2,color=TEAL); self.y-=21
        self.body(body)
    def body(self,body):
        for line in textwrap.wrap(body,width=91):
            if self.y<63:
                self.end();self.start('Continued')
            self.text(self.y,line,10.7)
            self.y-=15
        self.y-=14
    def picture(self,path):
        w,h,meta,blob=image_file(path)
        scale=min(497/w,598/h)
        obj=self.add(stream(f'/Type /XObject /Subtype /Image /Width {w} /Height {h} /BitsPerComponent 8 '+meta,blob))
        self.resource=f'/XObject << /Evidence {obj} 0 R >>'
        self.cmd.append(f'q {w*scale:.2f} 0 0 {h*scale:.2f} 49 {673-h*scale:.2f} cm /Evidence Do Q')
    def end(self):
        self.text(30,'Database Development with PL/SQL    /    Advanced programming and auditing',9,1,color=GRAY)
        self.text(30,str(len(self.pages)+1),10,2,x=532,color=TEAL)
        cnt=self.add(stream('',('\n'.join(self.cmd)).encode()))
        self.pages.append(self.add(f'<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 3 0 R /F2 4 0 R /F3 5 0 R >> {self.resource} >> /Contents {cnt} 0 R >>'.encode()))
    def save(self,path):
        self.objects[0]=b'<< /Type /Catalog /Pages 2 0 R >>'
        self.objects[1]=('<< /Type /Pages /Count '+str(len(self.pages))+' /Kids ['+' '.join(f'{x} 0 R' for x in self.pages)+'] >>').encode()
        doc=bytearray(b'%PDF-1.4\n%\xe2\xe3\xcf\xd3\n')
        offsets=[]
        for i,obj in enumerate(self.objects,1):
            offsets.append(len(doc));doc+=f'{i} 0 obj\n'.encode()+obj+b'\nendobj\n'
        start=len(doc);n=len(offsets)+1
        doc+=f'xref\n0 {n}\n0000000000 65535 f \n'.encode()
        for offset in offsets:
            doc+=f'{offset:010} 00000 n \n'.encode()
        doc+=f'trailer\n<< /Size {n} /Root 1 0 R >>\nstartxref\n{start}\n%%EOF\n'.encode()
        temp=path.with_suffix('.tmp');temp.write_bytes(doc);temp.replace(path)

def main():
    pdf=PDF()
    pdf.start('Who can change an encounter?')
    pdf.section('1   Holiday window and calendar boundaries',
      'The owner loads the holiday calendar in advance. UPCOMING_START takes the first of the planning month, adds 32 days and truncates to the next first. The window includes that date and excludes the following first. Planning on 31 December 2026 therefore covers 1–31 January 2027. At execution the policy uses the Kigali date, looks up the active calendar and checks the holiday first. A listed Saturday such as 2 January is denied. ISO week offsets zero to four block Monday through Friday. Each new planning period needs a checked holiday list.')
    pdf.section('2   Why one compound trigger?',
      'Six simple triggers check statement permissions on the other business tables. CLOSE_APPROACH also changes the alert queue. Its compound trigger checks the statement once, gathers IDs as Oracle changes rows, then reads the affected encounters after the statement. A row trigger querying its own changing table can raise ORA-04091. The final section processes the IDs together and avoids that read during the row phase.')
    pdf.section('3   What survives a rollback?',
      'The policy writes the session user, PDB, time, effective day, table, operation, result and reason in an autonomous transaction. It commits that entry before raising ORA-20200 for a denied statement. ALLOWED means the calendar permitted an attempt. Even a permitted statement can fail a constraint or be rolled back. A privilege failure happens before the DML trigger and appears in the reader test log.')
    pdf.section('4   SQL Trace and TKPROF',
      'Two separate sessions select the same first 100 open alert IDs in ID order. One updates each alert separately. The second updates the set in one statement. Both tests roll back. Statement-level auditing adds work per UPDATE. Close other writers during measurement and compare the marked SQL, including parse, execute and fetch statistics in seconds.')
    report=ROOT/'trace/comparison.md'
    if report.exists() and all((ROOT/'trace'/f'{k}_tkprof.txt').exists() for k in ('row','bulk')):
        lines=report.read_text(encoding='utf8').splitlines()
        for line in lines:
            if line.startswith('|') and not line.startswith('|---'):
                a,b,c,d,e=[v.strip() for v in line.strip('|').split('|')]
                pdf.text(pdf.y,f'{a:<16} {b:<10}{c:>9}{d:>11}{e:>12}',10.5,3)
                pdf.y-=15
        pdf.y-=8
        pdf.body(' '.join(line for line in lines if line.startswith(('The UPDATE','Measured','Prefer'))))
    else:
        pdf.body('Local measurement pending. The expected difference is 100 UPDATE executions versus one. Oracle must supply the actual counts and timings. No timing can be inferred from the number of calls alone.')
    pdf.end();pdf.start('Access control and evidence')
    pdf.section('5   Accounts and permissions',
      'KENNY_ADMIN owns the objects and the test clock. NW_EMPLOYEE_TEST uses reporting views and approved routines to record an encounter or acknowledge an alert. It cannot edit base tables or change the calendar. NW_READER_TEST can read the supplied reports and encounters. The reader test expects Oracle to reject an UPDATE with ORA-01031.')
    pdf.section('6   Passing input safely',
      'The Python service validates the length and type of each field. It transports text as hexadecimal and decodes it into SQL*Plus bind variables. Stored lookups use static predicates. The test sends a quoted condition as part of a designation and expects no match, then searches for 2025 UC11 to verify that a real designation still works.')
    pdf.section('7   Testing date-dependent behaviour',
      'The owner sets a session-only test date. The test requires denials for INSERT, UPDATE and DELETE on Tuesday 5 January 2027, an allowed Sunday insert on 3 January and a denied holiday insert on Saturday 2 January. It verifies seven decision rows after rollback and clears the clock on success or exception. Separate employee sessions always use the real date.')
    feedback=' '.join(x.strip() for x in (ROOT/'docs/phase6_feedback.md').read_text(encoding='utf-8-sig').splitlines() if not x.startswith('#')).strip()
    pdf.section('8   Student feedback',feedback or 'Reserved for the student after the local test run.')
    captures=sorted(p for p in (ROOT/'screenshots').glob('phase6-*') if p.suffix.lower() in ('.jpg','.jpeg','.png'))
    pdf.section('Evidence and calendar source',
      (f'{len(captures)} student captures follow. ' if captures else 'Student screenshots pending. ')+
      'The holiday list follows Rwanda’s Protocol Handbook (Ministry of Foreign Affairs and International Cooperation, p. 36). See entry 8 in the research log. The test logs and both formatted trace files accompany this report after execution.')
    pdf.end()
    for capture in captures:
        pdf.start(capture.stem.replace('phase6-','').replace('-',' ').title()[:39])
        pdf.picture(capture);pdf.end()
    pdf.save(ROOT/'docs/phase6_report.pdf')
    print('Updated docs/phase6_report.pdf. Screenshots:',len(captures),' Feedback:',bool(feedback))

if __name__=='__main__':
    main()
