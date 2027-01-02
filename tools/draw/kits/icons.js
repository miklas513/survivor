// Shared parts of all icons. Every icon is drawn around its centre, from -128 to 128.
const IC={wood:['#b08a62','#6f4f58'],dark:['#7d5b50','#4a3550'],iron:['#a9b1c9','#666e94'],steel:['#dfe4f0','#8f98ba'],copper:['#c17a55','#7b4257'],gold:['#ffc93c','#c47f35'],paper:['#f3e8cb','#bfa898'],cyan:['#35e0ff','#1b8fc9'],ice:['#d3f3fb','#7fb6dc'],red:['#d8526b','#8c2f5c'],violet:['#9a78e0','#57409c'],blue:['#4c5fb0','#2c3478'],green:['#86c07a','#47806a'],leaf:['#5fa585','#356a6c'],poison:['#c9e04c','#7c9c3c'],flame:['#ff9f43','#d8603f'],fire:['#ffd75a','#f29a3c'],leather:['#a9704f','#683f52'],bone:['#f6efdc','#b9abb8'],rock:['#a59fb8','#675f88'],pink:['#ff8fa3','#c34f78'],cloth:['#c8524e','#82304f'],night:['#3a3f74','#232750']};
const ic=(g,d,c,o)=>S(g,d,c[0],c[1],{lw:5,sh:[-8,-9],...o});
// small motifs are enlarged and centred until they fill 91 % of the frame
function icIcon(name,f,o={}){LAYER='body';GB=1;LW=o.lw||1.45;seed=o.seed||77;part=0;DEF=null;const b=bounds(icLayer(f))||[0,0,255,255],w=b[2]-b[0],h=b[3]-b[1],k=Math.max(1,Math.min(1.35,233/Math.max(w,h))),mx=k>1?128-(b[0]+b[2])/2:0,my=k>1?128-(b[1]+b[3])/2:0;picture('assets/icons/'+name,256,256,g=>{g.save();g.translate(128,128);g.scale(k,k);g.translate(mx,my);f(g);g.restore()},{lw:1.45,...o})}

// what f draws, on its own sheet of the same size
function icLayer(f){const c=cv(256,256),h=c.getContext('2d');h.translate(128,128);f(h);return c}
function icTint(c,color){const t=cv(c.width,c.height),h=t.getContext('2d');h.drawImage(c,0,0);h.globalCompositeOperation='source-in';h.fillStyle=color;h.fillRect(0,0,t.width,t.height);return t}
function icSpread(g,c,r){for(let i=0;i<28;i++){const a=i/28*TAU;g.drawImage(c,-128+Math.cos(a)*r,-128+Math.sin(a)*r)}}
// ultra weapons: a second outline in gold around everything
function icUltra(name,f,k=.9){icIcon('ultra/'+name,g=>{const c=icLayer(h=>{h.scale(k,k);f(h)});icSpread(g,icTint(c,INK),11);icSpread(g,icTint(c,'#ffc93c'),7);g.drawImage(icTint(c,INK),-128,-128);g.drawImage(c,-128,-128)})}
// flat paint without ink
function icDaub(g,d,c,al=1){g.save();g.globalAlpha=al;trace(g,wob(sample(d),1.5));g.fillStyle=c;g.fill();g.restore()}
// several brush hairs side by side along one way
function icStreaks(g,d,n,w,c,o={}){const p=sample(d,2);for(let i=0;i<n;i++){const off=(i/(n-1||1)-.5)*w,a=p.length*rr(0,o.lag??.25)|0,b=p.length*(1-rr(0,o.lag??.2))|0;const q=p.slice(a,b).map(([x,y],k)=>{const m=p[Math.min(p.length-1,a+k+2)],e=p[Math.max(0,a+k-2)],dx=m[0]-e[0],dy=m[1]-e[1],l=Math.hypot(dx,dy)||1;return[x-dy/l*off,y+dx/l*off]});if(q.length>4)ink(g,q,(o.lw||3)*rr(.6,1.3),{taper:1,c:i%3===1?(o.c2||c):c})}}
function icSpark(g,x,y,r,c='#fff3c4',t=.2){trace(g,wob(sample(star4(x,y,r,t),1),.8));g.fillStyle=c;g.fill()}
function icDot(g,x,y,r,c=INK){g.fillStyle=c;g.beginPath();g.ellipse(x,y,r,r*.9,.3,0,7);g.fill()}
function icRivets(g,ps,r=3.4){for(const[x,y]of ps){icDot(g,x,y,r);icDot(g,x-r*.3,y-r*.35,r*.4,'#e7ebf7')}}
function icTurned(g,x,y,a,s,f){g.save();g.translate(x,y);g.rotate(a);g.scale(s,s);f();g.restore()}

// --- motifs ---
function icMoon(g){ic(g,"M-34,-76 C14,-102 84,-66 84,-2 C84,62 20,98 -38,74 L-24,62 L-34,50 C6,54 36,30 36,-4 C36,-34 10,-62 -34,-76 Z",IC.gold,{lw:5.5,sh:[-12,-8]});line(g,"M-2,-76 C42,-72 70,-36 70,0",5,{c:"#fff3c4"});ink(g,wob(sample("M50,14 C60,10 64,24 54,28 C46,28 44,18 50,14 Z",1),.6),2.8);ink(g,wob(sample("M42,-40 C48,-42 52,-34 46,-31 C41,-31 38,-37 42,-40 Z",1),.6),2.4);line(g,"M10,66 L16,54",2.8);line(g,"M26,62 L34,54",2.6)}
function icPaperStar(g,r=60){const arm=`M0,0 L${-r*.3},${-r*.24} C${-r*.2},${-r*.6} ${-r*.1},${-r*.85} 0,${-r*1.06} C${r*.16},${-r*.8} ${r*.26},${-r*.5} ${r*.26},${-r*.2} Z`;for(let i=0;i<4;i++)icTurned(g,0,0,i*TAU/4+.03*i,1,()=>{ic(g,arm,IC.paper,{lw:4.2,sh:[-r*.17,0]});line(g,`M0,${-r*.1} L0,${-r*.9}`,2)});icDaub(g,star4(0,0,r*.3,.78),'#35e0ff');ink(g,wob(sample(star4(0,0,r*.3,.78),1),.8),2.6)}
function icBoneDagger(g){// fish bone with a wrapped handle, points up
 for(const[y,w]of[[-50,13],[-32,20],[-14,25],[4,24]])for(const s of[-1,1]){const d=`M${s*4},${y+6} C${s*w*.6},${y+4} ${s*w},${y-6} ${s*(w+3)},${y-17}`;line(g,d,12,{taper:0,heavy:0});line(g,d,5.5,{c:'#f6efdc',taper:0,heavy:0})}
 ic(g,'M-9,24 C-12,-20 -9,-60 1,-104 C10,-62 13,-20 9,24 Z',IC.bone,{lw:4.4,sh:[-5,0]});
 ic(g,'M-24,20 C-10,14 12,14 25,21 L22,36 C8,31 -8,31 -22,35 Z',IC.copper,{lw:4,sh:[-3,-5]});ic(g,'M-9,34 L9,34 L11,80 L-10,80 Z',IC.leather,{lw:4.2,sh:[-5,0]});for(const y of[44,56,68])line(g,`M-9,${y+4} L10,${y-3}`,3,{c:'#efe3c4'});ic(g,'M-12,78 C-4,72 8,72 13,79 C16,92 6,98 0,97 C-9,97 -15,90 -12,78 Z',IC.gold,{lw:3.8,sh:[-3,-5]})}
function icNeedle(g,l=100){ic(g,`M-15,${l*.42} L-20,${-l*.1} L2,${-l} L18,${-l*.06} L13,${l*.5} L-2,${l*.72} Z`,IC.ice,{lw:4.6,sh:[-10,0]});line(g,`M1,${-l*.84} L-3,${-l*.08} L-2,${l*.58}`,2.6,{c:'#4f8fc4'});line(g,`M-3,${-l*.08} L15,${-l*.05}`,2.2,{c:'#4f8fc4'});line(g,`M-11,${l*.3} L-13,${-l*.06} L-7,${-l*.34}`,4.4,{c:'#ffffff'})}
function icGhost(g,c=['#5fe9ff','#1f9fd0']){ic(g,'M-52,40 C-66,8 -54,-22 -34,-38 C-36,-58 -24,-82 -2,-102 C-4,-82 6,-72 20,-62 C22,-72 22,-78 30,-88 C34,-66 52,-44 58,-16 C64,14 56,42 38,58 L26,44 L14,66 L0,50 L-16,66 L-28,46 Z',c,{lw:5.5,sh:[-12,-8]});
 icDaub(g,'M-22,-28 C-16,-46 -4,-56 0,-72 C8,-56 26,-50 32,-26 C14,-40 -6,-40 -22,-28 Z','#d6fbff',.85);
 for(const[x,y,r,t]of[[-20,-10,13,-.3],[22,-12,15,.3]]){g.fillStyle=INK;g.beginPath();g.ellipse(x,y,r*.8,r*1.15,t,0,7);g.fill();icDot(g,x+1,y+2,4.5,'#eafdff')}line(g,"M-34,-28 L-10,-18",6.5,{taper:0});line(g,"M40,-32 L12,-20",6.5,{taper:0});
 ic(g,'M-32,18 C-10,26 16,26 40,14 C42,32 30,44 4,46 C-18,46 -32,36 -32,18 Z',['#23305c',null],{lw:3.6});for(const[x,y,h]of[[-24,21,13],[-8,24,16],[8,24,13],[24,20,15]])ic(g,`M${x-7},${y-1} L${x},${y+h} L${x+7},${y-1} Z`,IC.bone,{lw:2.4,sh:[-2,0]})}
function icPropeller(g){// half a ship propeller on a handle, handle down
 ic(g,"M-11,-30 L10,-32 L13,104 C6,112 -8,112 -14,104 Z",IC.wood,{lw:5,sh:[-7,0]});for(const y of[62,76,90])line(g,`M-13,${y+5} L13,${y-4}`,5,{c:"#efe3c4"});
 ic(g,"M-14,-26 C-30,-34 -44,-62 -76,-84 C-104,-78 -112,-30 -96,6 C-88,30 -66,36 -54,22 C-42,4 -28,-6 -14,-10 Z",IC.copper,{lw:6,sh:[-10,-10]});line(g,"M-84,-66 C-96,-44 -96,-16 -84,8",5,{c:"#f0b58c"});line(g,"M-66,-52 C-58,-38 -44,-28 -26,-22",3);
 ic(g,"M14,-28 C34,-38 46,-64 74,-82 L82,-64 L96,-62 L92,-44 L106,-30 C106,-6 98,22 82,28 C62,32 50,6 14,-10 Z",IC.copper,{lw:6,sh:[-10,-10]});line(g,"M70,-62 C58,-44 46,-32 28,-24",3);line(g,"M88,0 C82,12 76,16 70,16",5,{c:"#f0b58c"});
 ic(g,"M-26,-18 C-26,-44 24,-46 26,-20 C28,4 -24,8 -26,-18 Z",IC.gold,{lw:5.4,sh:[-7,-7]});icDot(g,0,-18,7)}
function icStarChunk(g){ic(g,'M-46,-10 L-22,-22 L-16,-52 L8,-34 L36,-46 L36,-16 L60,4 L34,20 L30,50 L4,38 L-26,52 L-28,24 Z',['#ffc46b','#b56a58'],{lw:5.5,sh:[-12,-10]});icDaub(g,'M-10,-10 L8,-20 L22,-6 L16,14 L-6,16 L-18,4 Z','#35e0ff');ink(g,wob(sample('M-10,-10 L8,-20 L22,-6 L16,14 L-6,16 L-18,4 Z',1),1),3);icDaub(g,'M-4,-4 L6,-10 L10,0 L0,6 Z','#eafdff');line(g,'M-28,-16 L-14,-8',3);line(g,'M28,14 L18,10',3);line(g,'M4,36 L6,20',3)}
function icSeed(g){ic(g,'M0,62 C-48,54 -58,6 -40,-24 C-26,-46 24,-48 40,-24 C60,8 46,54 0,62 Z',['#b8ee8a','#4f9c74'],{lw:5.5,sh:[-13,-10]});line(g,'M0,54 C-10,24 -8,-6 0,-34',3.4);line(g,'M-24,44 C-34,20 -32,-6 -20,-26',3);line(g,'M26,42 C34,20 32,-8 20,-28',3);icDaub(g,'M-30,-8 C-28,-22 -18,-30 -8,-30 C-20,-20 -24,-4 -24,10 Z','#f0ffd8');
 ic(g,'M-44,-22 C-30,-44 30,-46 44,-22 C36,-10 24,-18 16,-10 C6,-20 -6,-20 -14,-10 C-24,-18 -36,-12 -44,-22 Z',IC.leather,{lw:4.4,sh:[-4,-5]});
 line(g,'M2,-36 C0,-52 -4,-60 -2,-72',8,{taper:0});line(g,'M2,-36 C0,-52 -4,-60 -2,-72',3.6,{c:'#86c07a',taper:0});
 ic(g,'M-2,-66 C-16,-96 -50,-102 -72,-88 C-62,-62 -32,-52 -2,-66 Z',IC.green,{lw:4.6,sh:[-4,-9]});line(g,'M-10,-70 C-28,-82 -44,-86 -60,-85',2.6);
 ic(g,'M0,-66 C6,-98 38,-110 62,-98 C58,-70 32,-54 0,-66 Z',IC.green,{lw:4.6,sh:[-4,-9]});line(g,'M8,-70 C24,-84 38,-92 52,-92',2.6)}
function icCutlass(g){// points up, curved
 ic(g,'M-13,30 C-16,-20 -10,-66 30,-110 C30,-58 24,-10 14,30 Z',IC.steel,{lw:5.4,sh:[-9,0]});line(g,'M22,-84 C4,-50 -2,-12 -2,22',3,{c:'#7f87a8'});line(g,'M-7,16 C-9,-16 -4,-46 8,-70',4.4,{c:'#ffffff'});
 ic(g,'M-10,44 L10,44 L12,88 L-10,90 Z',IC.leather,{lw:4.4,sh:[-5,0]});for(const y of[56,67,78])line(g,`M-10,${y+4} L11,${y-3}`,3,{c:'#efe3c4'});
 line(g,'M26,38 C44,52 40,82 10,92',13,{taper:0,heavy:0});line(g,'M26,38 C44,52 40,82 10,92',6.5,{c:'#ffc93c',taper:0,heavy:0});
 ic(g,'M-34,30 C-14,22 14,22 34,32 L30,46 C12,40 -12,40 -32,46 Z',IC.gold,{lw:4.6,sh:[-4,-6]})}
function icBolt(g,c=IC.cyan){ic(g,'M26,-112 L-46,8 L-10,2 L-38,110 L48,-22 L10,-16 Z',c,{lw:5.6,sh:[-7,-4]});line(g,'M16,-84 L-26,-8 L4,-12 L-18,64',5,{c:'#e6fdff'})}
function icLink(g,x,y,a,s=1){icTurned(g,x,y,a,s,()=>{const d='M-26,0 C-26,-20 26,-20 26,0 C26,20 -26,20 -26,0 Z';ink(g,wob(sample(d),1),17);ink(g,wob(sample(d),1),8,{c:'#a9b1c9',heavy:0});line(g,'M-20,-9 C-8,-15 8,-15 18,-10',3,{c:'#eef1fa'})})}
function icBall(g,r=54){const k=r*.56,d=`M0,${-r} C${k},${-r} ${r},${-k} ${r},0 C${r},${k} ${k},${r} 0,${r} C${-k},${r} ${-r},${k} ${-r},0 C${-r},${-k} ${-k},${-r} 0,${-r} Z`;ic(g,d,['#5c628c','#353a66'],{lw:5.6,sh:[-11,-10]});const c=`M${-r*.5},${-r*.1} L${-r*.14},${-r*.28} L${r*.02},${-r*.62} L${r*.16},${-r*.16} L${r*.58},${r*.02} L${r*.18},${r*.2} L${r*.04},${r*.62} L${-r*.16},${r*.18} Z`;icDaub(g,c,'#35e0ff');ink(g,wob(sample(c,1),.8),2.8);icSpark(g,r*.02,0,r*.26,'#eafdff',.4);line(g,`M${-r*.72},${-r*.2} C${-r*.66},${-r*.5} ${-r*.5},${-r*.68} ${-r*.26},${-r*.76}`,4.4,{c:'#a9b1c9'})}
function icFlame(g,s=1){ic(g,'M-40,64 C-84,34 -78,-22 -46,-46 C-30,-60 -6,-60 6,-78 C10,-60 20,-58 32,-72 C48,-88 64,-92 84,-112 C80,-90 86,-82 104,-84 C92,-66 92,-54 104,-44 C86,-40 78,-26 74,-8 C84,-8 90,-4 96,4 C76,10 70,24 60,42 C40,74 -8,86 -40,64 Z',IC.flame,{lw:5.6,sh:[-8,-9]});icDaub(g,'M-36,52 C-70,24 -62,-16 -38,-34 C-10,-52 18,-46 36,-60 C50,-70 62,-76 72,-88 C70,-68 62,-54 66,-36 C56,-30 52,-12 54,2 C48,40 0,74 -36,52 Z','#ffd75a')}
function icHeart(g,c,o){ic(g,'M2,96 C-46,62 -98,26 -96,-28 C-92,-84 -28,-96 2,-48 C30,-96 96,-82 98,-26 C98,28 48,62 2,96 Z',c,{lw:6,sh:[-15,-13],...o});line(g,'M-76,-34 C-74,-56 -56,-68 -38,-62',7,{c:'#ffe3e2'})}
function icBoot(g,c=IC.leather){ic(g,'M-46,-84 C-20,-92 12,-92 34,-84 L30,-10 C40,8 78,8 90,32 C98,50 92,62 84,66 L-46,68 C-54,40 -40,0 -44,-40 Z',c,{lw:6,sh:[-12,-9]});ic(g,'M-50,60 L92,56 L94,76 L26,78 L24,70 L-8,70 L-10,82 L-52,82 Z',IC.dark,{lw:5,sh:[-4,-7]});ic(g,'M-54,-94 C-20,-106 16,-106 42,-95 L40,-66 C16,-76 -20,-76 -50,-64 Z',IC.paper,{lw:5,sh:[-6,-8]})}
function icGlove(g,c=IC.leather){ic(g,'M-36,52 C-52,20 -60,-4 -84,-20 C-94,-36 -74,-50 -58,-40 L-38,-20 C-42,-50 -50,-74 -40,-84 C-26,-92 -20,-78 -16,-60 C-14,-84 -16,-106 -2,-108 C14,-108 12,-86 12,-62 C16,-84 20,-102 34,-98 C46,-92 40,-70 36,-50 C42,-66 52,-78 64,-70 C72,-58 60,-38 54,-18 C50,10 50,30 40,54 Z',c,{lw:6,sh:[-9,-9]});line(g,'M-14,-56 L-12,-30',3.2);line(g,'M13,-58 L10,-30',3.2);line(g,'M36,-50 L30,-26',3.2);line(g,'M-40,-18 C-28,-8 -24,4 -26,18',3.6)}
