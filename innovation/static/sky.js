// Rukundo Kenny | 20252SEN454 | Group D | Night Watch
// A tiny observatory in a cavern. Draw once at a low resolution, then animate only lights and water.
(() => {
  const sky=document.getElementById('sky'), frame=sky.parentElement;
  const still=document.createElement('canvas'), g=still.getContext('2d'), pen=sky.getContext('2d');
  const motion=window.matchMedia('(prefers-reduced-motion: reduce)');
  let W,H,light=[],stars=[],ripples=[],seed,night=0,paused=motion.matches;
  const dice=n=>{seed=(Math.imul(1664525,seed)+1013904223)>>>0;return Math.floor(n*seed/4294967296);};
  const box=(x,y,w,h,c,ctx=g)=>{ctx.fillStyle=c;ctx.fillRect(Math.round(x),Math.round(y),w,h);};
  function sprite(pattern,x,y,palette,ctx=g){
    pattern.forEach((s,i)=>[...s].forEach((v,j)=>{if(palette[v])box(x+j,y+i,1,1,palette[v],ctx);}));
  }
  function build(){
    seed=454; light=[];stars=[];ripples=[];
    W=sky.width=still.width=Math.max(140,Math.round(frame.clientWidth/2.7));
    H=sky.height=still.height=Math.max(70,Math.round(frame.clientHeight/2.7));
    const lake=H-13, tower=Math.floor(W*.81);
    const colors=['#09091c','#0d0c24','#110e2d','#171238','#201549','#301959','#482062'];
    for(let y=0;y<lake;y++) {
      const k=Math.floor(y*colors.length/lake);
      box(0,y,W,1,colors[k]);
      if(y && Math.floor((y-1)*colors.length/lake)<k)
        for(let x=y%2;x<W;x+=2)box(x,y,1,1,colors[k-1]);
    }
    for(let i=0;i<W*.27;i++) {
      const x=dice(W),y=dice(lake-3);
      box(x,y,1,1,['#605598','#3d4070','#9a749c'][dice(3)]);
      if(i%5===0)stars.push([x,y,dice(22)]);
    }
    const moon=Math.floor(W*.68);
    for(let y=-6;y<=6;y++)for(let x=-6;x<=6;x++)
      if(x*x+y*y<41&&(x+3)**2+(y+2)**2>=33)
        box(moon+x,17+y,1,1,(x+y)%3?'#ffe7a2':'#ffa986');
    for(let k=0;k<3;k++){
      let height=6;
      for(let x=0;x<W;x++){
        height=Math.max(1,Math.min(17,height+dice(3)-1));
        const h=Math.round(3+height*.5+(7-2*k)*(1+Math.sin(x*.07+k*2.5))+.5*dice(4));
        box(x,lake-h,1,h,['#281647','#16132e','#0d0d23'][k]);
        if(k===1&&dice(14)===0)box(x,lake-h+1,1,1,'#e78089');
      }
    }
    box(0,lake,W,H-lake,'#10142f');
    for(let n=0;n<W*.66;n++)ripples.push([dice(W),lake+dice(H-lake),1+dice(6),dice(13)]);
    // Rock shelf and listening station
    for(let i=tower-24;i<W;i++){
      let h=lake-7-Math.floor((i-tower+24)*.13)-dice(3);
      box(i,h,1,H-h,'#08091a');box(i,h,1,1,dice(4)?'#105059':'#309482');
      if(dice(5)===1)box(i,h+1,1,dice(8),'#102536');
    }
    const dish=[
      '...............x.......','...............w.......','.......s......w........',
      '........s....w.........','.........s..w..........','..........sw...........',
      '.....n.....w...........','.....mn.....w..........','.....hmm.....w.........',
      '......hmmn....w........','......dhmmmnnnnw.......','.......ddhhmmmw........',
      '........dddddd.........','..........hm...........','.........dhhd..........',
      '........dh..hd.........','.......dh....hd........','......nnnnnnnnnn.......',
      '......dddddddddd.......','......ddyyddyydd.......','......dddddddddd.......'
    ];
    sprite(dish,tower-11,lake-30,{x:'#ffe2ab',w:'#9eafdb',s:'#ff9b93',h:'#48457c',m:'#7e8ba7',d:'#171837',n:'#bcd1e3',y:'#ffa870'});
    for(let x=W-1;x>W-32;x--){
      const h=2+dice(5)+Math.floor((x-W+32)*.44);
      box(x,0,1,h,'#09091c');
      if(dice(4)===0){
        let length=3+dice(20);
        box(x,h,1,length,'#165255');
        for(let y=2;y<length;y+=3)box(x+(y%2?-1:1),h+y,1,2,'#24837b');
        box(x-1,h+length,3,2,'#a53375');box(x,h+length+2,1,1,'#ff9b91');
      }
    }
    for(let i=0;i<21;i++)light.push([W-dice(Math.floor(W*.43)),lake-4-dice(30),dice(60)]);
    draw();
  }
  function draw(){
    pen.drawImage(still,0,0);
    for(const [x,y,s] of stars){
      let t=(night+s)%34;
      if(t<6)box(x,y,1,1,'#ded3f2',pen);
      if(t===2){box(x-1,y,3,1,'#b5a0e3',pen);box(x,y-1,1,3,'#b5a0e3',pen);}
    }
    for(const [x,y,s] of light){
      const k=(s+night)%60;
      if(k>=31)continue;
      box(x+2*Math.sin(k*.22),y-k*.11,1,1,k<5||k>24?'#459f88':'#94fac4',pen);
    }
    for(const [x,y,w,s] of ripples){
      const c=Math.abs(x-W*.68)<8?'#795071':s%2?'#1e2854':'#19214a';
      box(x+Math.sin((s+night)*.27),y,w,1,c,pen);
    }
    if(night%90<13){
      let k=night%90;
      for(let i=0;i<5;i++)box(W*.62-2*k+i,7+k-i*.5,1,1,['#ffe4ba','#fc9c93','#d37883','#a45883','#78406e'][i],pen);
    }
  }
  const btn=document.getElementById('motion');
  function label(){btn.textContent=paused?'Play sky':'Pause sky';}
  btn.onclick=()=>{paused=!paused;label();};
  motion.addEventListener('change',()=>{paused=motion.matches;label();});
  label(); new ResizeObserver(build).observe(frame);
  setInterval(()=>{if(!document.hidden&&!paused&&W){night++;draw();}},155);
})();
