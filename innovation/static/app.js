// Rukundo Kenny | 20252SEN454 | Group D | Night Watch
'use strict';
const $ = id => document.getElementById(id);
const fmt = (x,n=0) => x==null?'—':Number(x).toLocaleString('en-US',{maximumFractionDigits:n});
const esc = s => String(s??'—').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const badge = s => s?`<span class="badge ${esc(s)}">${esc(s)}</span>`:'—';
const date = x => x?x.slice(0,10):'—';
const pageSize=12;
let db, tab='events', page=0, period=[], rows=[], selected, loading=false, timerHandle=null;
const live = () => db?.mode==='oracle';
const say = (value,good=false) => {
  $('notice').hidden=!value; $('notice').className=good?'success':'';
  $('notice').textContent=value||'';
};
async function request(path,body){
  const response=await fetch('/api/'+path,body?{
    method:'POST',headers:{'Content-Type':'application/json','X-Night-Watch':document.querySelector('meta[name=nw-token]').content},
    body:JSON.stringify(body)
  }:{cache:'no-store'});
  const data=await response.json();
  if(!response.ok) throw Error(data.error||'Request failed.');
  return data;
}
function reset(){
  ['find','level','state','decision'].forEach(k=>$(k).value='');
  $('sort').value='au';period=[];page=0;
}
function navigate(to){
  if(!db)return;
  tab=to;reset();render();
}
function metric(title,value,note){
  return `<div class="metric"><span>${title}</span><b>${fmt(value)}</b><small>${esc(note)}</small></div>`;
}
function render(){
  if(!db)return;
  const h=db.health, events=db.events;
  $('ready').hidden=false;
  $('source').textContent=live()?'Oracle connected':'CSV preview';
  $('source').className=live()?'':'preview';
  $('heading').textContent={events:'Encounter desk',alerts:'Alert review',audit:'Audit log'}[tab];
  document.querySelectorAll('[data-nav]').forEach(b=>b.dataset.nav===tab?b.setAttribute('aria-current','page'):b.removeAttribute('aria-current'));
  $('identity').textContent=h.pdb+'  /  '+h.operator;
  $('clock').textContent=live()?'Last refresh  '+h.time+'  ·  Kigali':'Source files  /  2 Dec 2026';
  $('tiles').innerHTML=metric('Asteroids',h.objects,'Distinct designations')+
    metric('Encounters',events.length,'All dates')+
    ['HIGH','WATCH'].map(x=>{
      const band=events.filter(r=>r.level===x);
      return metric(x+' band',band.length,live()?fmt(band.filter(r=>r.state==='OPEN').length)+' open alerts':'CSV distance estimate');
    }).join('');
  $('rule').textContent=`HIGH includes distances through ${h.high} AU. WATCH covers larger distances through ${h.watch} AU. The bands prioritize review and do not estimate impact probability. Imported dates follow the source snapshot.`;
  $('observations').hidden=tab==='audit'; $('audit').hidden=tab!=='audit';
  $('state').hidden=!live(); $('level').lastElementChild.disabled=tab==='alerts';
  $('new').disabled=!live()||loading;
  if(tab==='audit'){
    const decisions=db.audit.filter(r=>!$('decision').value||r.result===$('decision').value);
    $('auditList').innerHTML=decisions.map(r=>`<tr>${[r.time,r.user,r.date,r.table,r.op].map(x=>'<td>'+esc(x)+'</td>').join('')}<td>${badge(r.result)}</td><td>${esc(r.reason)}</td></tr>`).join('')||
     `<tr><td class="empty" colspan="7">${live()?'No matching policy decisions.':'Connect to Oracle to view real policy decisions.'}</td></tr>`;
    return;
  }
  const q=$('find').value.toLowerCase().trim(), band=$('level').value, state=$('state').value,sort=$('sort').value;
  const now=new Date().toISOString().slice(0,19);
  rows=events.filter(r=> (tab!=='alerts'||r.level)
    && (!band||band===(r.level||'NONE')) && (!state||r.state===state)
    && (!q||[r.des,r.name,r.id].some(s=>s?.toLowerCase().includes(q)))
    && (!period.length||r.utc?.startsWith(period[0]))
    && (sort!=='next'||r.utc>=now));
  if(sort==='au')rows.sort((a,b)=>(a.au??Infinity)-(b.au??Infinity));
  else rows.sort((a,b)=>((a.utc||'').localeCompare(b.utc||''))*(sort==='late'?-1:1));
  let nearest=rows.reduce((acc,r)=>r.au!=null&&(!acc||r.au<acc.au)?r:acc,null);
  graph(); drawNearest(nearest); drawTable();
}
function graph(){
  const labels=[],bins=new Map(), prefix=period[0]||'';
  const years=rows.filter(r=>r.utc).map(r=>+r.utc.slice(0,4));
  const first=years.length?Math.floor(Math.min(...years)/10)*10:1900;
  const last=years.length?Math.floor(Math.max(...years)/10)*10:2200;
  const step=prefix.length===3?1:prefix.length===4?0:Math.max(10,Math.ceil((last-first+1)/320)*10);
  if(step===0)for(let i=1;i<=12;i++)labels.push(prefix+'-'+String(i).padStart(2,'0'));
  else if(step===1)for(let i=0;i<=9;i++)labels.push(prefix+i);
  else for(let y=first;y<=last;y+=step)labels.push(String(y).padStart(4,'0'));
  for(const r of rows){
    if(!r.utc)continue;
    const key=step<=1?r.utc.slice(0,step?4:7):String(first+Math.floor((+r.utc.slice(0,4)-first)/step)*step).padStart(4,'0');
    bins.set(key,(bins.get(key)||0)+1);
  }
  const maximum=Math.max(1,...bins.values());
  $('chartTitle').textContent=step===1?'Years in '+prefix+'0s':step===0?'Months in '+prefix:step===10?'Encounters by decade':'Encounters per '+step+' years';
  $('countLabel').textContent=fmt(rows.length)+' in view';
  const hint=labels[0]+' – '+(step>1?Number(labels[labels.length-1])+step-1:labels[labels.length-1])+'  /  '+(step===0?'Hover or focus for monthly totals':step>10?'Narrow the search for decade detail':'Select a bar to zoom in');
  $('graphHint').textContent=hint;
  $('plot').replaceChildren();
  if(!rows.length){$('plot').innerHTML='<p class="empty">No matching encounters</p>';return;}
  labels.forEach((k,i)=>{
    const n=bins.get(k)||0, b=document.createElement('button');
    const range=step>1?k+'–'+(+k+step-1):k;
    b.className='bar'; b.title=range+' · '+fmt(n)+' encounters';b.setAttribute('aria-label',b.title);
    b.disabled=!n; b.innerHTML=`<i style="height:${100*n/maximum}%"></i>`;
    b.onfocus=b.onmouseenter=()=>$('graphHint').textContent=b.title;
    b.onblur=b.onmouseleave=()=>$('graphHint').textContent=hint;
    if(step===1||step===10)b.onclick=()=>{period=[step===1?k:k.slice(0,3)];page=0;render();};
    else b.style.cursor='default';
    if(i===0 || i===labels.length-1 || (labels.length>=7 && i===Math.floor(labels.length/2))){
      const tick=document.createElement('span');
      tick.className='tick'+(i===0?' first':i===labels.length-1?' last':'');
      tick.textContent=step===0?['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][i]:step===10?k+'s':k;
      b.append(tick);
    }
    $('plot').append(b);
  });

}
function drawNearest(r){
  if(!r){$('nearest').innerHTML='<p>Adjust your filters to see the closest approach.</p>';return;}
  const max=Math.max(2,Math.ceil(r.ld||0)), x=24+310*r.ld/max,moon=24+310/max;
  $('nearest').innerHTML=`<div class="row"><button class="link" id="nearestLink">${esc(r.des)}</button><strong>${fmt(r.au,9)}</strong></div>
    <svg viewBox="0 0 360 60" role="img" aria-label="Position on a linear scale of ${max} lunar distances">
    <path d="M24 19 H334" stroke="#6f8ba7"/><circle cx="24" cy="19" r="9" fill="#739fff"/>
    <circle cx="${moon}" cy="19" r="4" fill="#f6faff"/>
    <path d="M${x} 3v29" stroke="#57f0cc" stroke-width="2.5"/><circle cx="${x}" cy="19" r="4" fill="#57f0cc"/>
    <g fill="#d2e4f2" font-size="12"><text x="8" y="49">Earth</text><text x="334" y="49" text-anchor="end">${fmt(max)} LD</text>
    ${max<=6?`<text x="${moon}" y="49" text-anchor="middle">1 LD</text>`:''}</g></svg>
    <p>${esc(date(r.utc))} &nbsp; · &nbsp; ${fmt(r.ld,5)} lunar distances (LD)</p>`;
  $('nearestLink').onclick=()=>inspect(r);
}
function drawTable(){
  const start=page*pageSize, slice=rows.slice(start,start+pageSize);
  $('list').innerHTML=slice.map((r,i)=>`<tr><td><button class="link" data-row="${i}">${esc(r.des)}</button></td>
    <td>${date(r.utc)}</td><td>${fmt(r.au,9)}</td><td>${fmt(r.speed,2)}</td><td>${badge(r.level)}</td>
    <td>${esc(r.state==='ACKNOWLEDGED'?'Acknowledged':r.state==='OPEN'?'Open':'—')}</td><td><button class="link" data-row="${i}" aria-label="View ${esc(r.des)}">View ›</button></td></tr>`).join('')||
    '<tr><td colspan="7" class="empty">No encounters found. Try resetting your filters.</td></tr>';
  $('list').querySelectorAll('[data-row]').forEach(b=>b.onclick=()=>inspect(slice[+b.dataset.row]));
  $('resultCount').textContent=`${rows.length?fmt(start+1):0}–${fmt(start+slice.length)} of ${fmt(rows.length)}`;
  $('back').disabled=page===0; $('forward').disabled=start+slice.length>=rows.length;
}
function inspect(r){
  selected=r;
  $('objectTitle').textContent=r.des;
  if(timerHandle){clearInterval(timerHandle);timerHandle=null;}
  const distanceKm=r.au==null?null:Number(r.au)*149597870.7;
  const fields=[['Name',r.name],['Encounter ID',r.id],['Approach time',r.utc?.replace('T',' ')],['Distance (AU)',fmt(r.au,14)],
   ['Distance (km)',fmt(distanceKm,2)],['Distance (LD)',fmt(r.ld,5)],['Speed (km/s)',fmt(r.speed,4)],
   ['Diameter (km)',fmt(r.diam,5)],['Orbit class',r.orbit],['Catalogue PHA',r.pha],['Screening band',r.level],['Review',r.state]];
  $('details').innerHTML='<dl>'+fields.map(([k,v])=>`<dt>${esc(k)}</dt><dd>${esc(v)}</dd>`).join('')+'</dl>'+ 
   '<p class="timer-note">Countdown uses the source approach timestamp. The source reports its time scale as TDB, so this is an estimate.</p>'+ 
   '<p id="countdown" class="countdown" role="timer" aria-live="off"></p>';
  const updateCountdown=()=>{
    const el=$('countdown');
    if(!r.utc){el.textContent='Approach time unavailable';return;}
    const target=Date.parse(r.utc+'Z');
    if(!Number.isFinite(target)){el.textContent='Approach time unavailable';return;}
    let seconds=Math.floor((target-Date.now())/1000);
    if(seconds<=0){el.textContent='Approach time has passed';if(timerHandle){clearInterval(timerHandle);timerHandle=null;}return;}
    const days=Math.floor(seconds/86400);seconds%=86400;
    const hours=Math.floor(seconds/3600);seconds%=3600;
    const minutes=Math.floor(seconds/60);seconds%=60;
    el.textContent=`${days}d  ${hours}h  ${minutes}m  ${seconds}s remaining`;
  };
  updateCountdown();
  if(r.utc && Date.parse(r.utc+'Z')>Date.now())timerHandle=setInterval(updateCountdown,1000);
  $('ack').hidden=!live()||r.state!=='OPEN'||!r.aid;
  $('detail').querySelector('.message').textContent='';
  $('detail').showModal();
}
async function load(message){
  loading=true;$('refresh').disabled=true;$('new').disabled=true;
  try{
    db=await request('snapshot');page=0;
    say(message||(!live()?'Read-only preview of the supplied CSVs. Connect to Oracle for saved alerts and audit evidence.':db.health.restriction?'Writes restricted today · '+db.health.restriction:''),!!message);
    loading=false;render();
  }catch(e){
    $('source').textContent='Disconnected';$('ready').hidden=true;
    say((message?message+' ':'')+'Refresh failed. '+e.message+' Keep the launcher open and try again.');
  }finally{loading=false;$('refresh').disabled=false;}
}
async function submit(dialog,action,values){
  const b=dialog.querySelector('.primary');b.disabled=true;
  try{
    const result=await request(action,values);
    dialog.close();
    if(action==='record'){tab='events';reset();$('find').value=result.id;$('recordForm').reset();}
    await load(action==='record'?'Saved '+result.id+' · '+(result.level||'Outside the screening bands'):'Oracle confirmed the acknowledgement.');
  }catch(e){dialog.querySelector('.message').textContent=e.message;}
  finally{b.disabled=false;}
}
document.querySelectorAll('[data-nav]').forEach(b=>b.onclick=()=>navigate(b.dataset.nav));
document.querySelectorAll('.close').forEach(b=>b.onclick=()=>b.closest('dialog').close());
$('detail').addEventListener('close',()=>{if(timerHandle){clearInterval(timerHandle);timerHandle=null;}});
$('new').onclick=()=>{
  $('editor').querySelector('.message').textContent='';
  $('policy').textContent=db.health.restriction?'Oracle will reject writes today. '+db.health.restriction:'Oracle will screen this observation and record the policy decision.';
  $('editor').showModal();
};
$('recordForm').onsubmit=e=>{e.preventDefault();submit($('editor'),'record',Object.fromEntries(new FormData(e.target)));};
$('ack').onclick=()=>submit($('detail'),'acknowledge',{id:selected.aid});
$('refresh').onclick=()=>load();
$('reset').onclick=()=>{reset();render();};
$('clearTime').onclick=()=>{period=[];page=0;render();};
['find','level','state','sort','decision'].forEach(k=>$(k).oninput=()=>{page=0;render();});
$('back').onclick=()=>{page--;drawTable();};$('forward').onclick=()=>{page++;drawTable();};
load();
