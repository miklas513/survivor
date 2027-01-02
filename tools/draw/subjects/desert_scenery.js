// Riesengräber: what sticks out of the sand are parts of buried giants.
{const sand=['#f0dcae','#cfa982'];
// heap of sand that hides where a thing leaves the ground
const heap=(g,w,h=16,o=0)=>mdPiece(g,[[-w*.56+o,8,1],[-w*.4+o,-h*.5],[-w*.12+o,-h],[w*.16+o,-h*.7],[w*.38+o,-h*.9],[w*.58+o,8,1],[w*.2+o,15],[-w*.24+o,14]],sand,{lw:4.5,sh:[-4,-7]});
const steel=['#b3b4c6','#6f7096'],bronze=['#c79a66','#80566a'];
prop('obelisk',{w:360,h:460,foot:[180,420],upm:125,variants:3,shadow:[2.2,1.1],draw:(g,v)=>{const c=[bronze,steel,['#8fa9a3','#54708a']][v],k=[[0,-4,58,-120],[6,-118,50,-96],[12,-214,42,-92]];
 g.save();g.rotate([.05,-.07,.1][v]);
 const bend=[[0,.1,.26],[0,-.12,-.3],[0,.18,.5]][v];
 g.save();for(let s=0;s<3;s++){const[,,w,h]=k[s];g.rotate(bend[s]);if(s){S(g,mdOval(0,2,w*.66,20),'#3a3763','#2b2850',{lw:5});for(const x of[-18,0,18])line(g,`M${x},-10 L${x},14`,4,{c:'#8a7f9e',taper:0})}
  const top=s==2;mdPiece(g,top?[[-w,0,1],[-w*1.02,h*.5],[-w*.72,h*.92],[0,h*1.12],[w*.72,h*.94],[w*1.02,h*.5],[w,0,1],[0,10]]:[[-w,0,1],[-w*.92,h*.5],[-w*1.0,h+6,1],[0,h-2],[w*1.0,h+6,1],[w*.9,h*.5],[w,0,1],[0,10]],c,{lw:6.5,sh:[-w*.4,-10],in(h2){dry(h2,-w*.4,h*.5,70,-1.5,w*.5,'#ffffff',.3)}});
  mdBolt(g,-w*.66,h*.5,5);mdBolt(g,w*.62,h*.46,5);
  if(top)mdPiece(g,[[-w*.46,h*.34],[-w*.4,h*.82],[0,h*.98],[w*.38,h*.82],[w*.44,h*.34],[0,h*.24]],MD.cream,{lw:5});
  if(s==0){line(g,'M-30,-70 L-12,-52 L-20,-34 L-4,-20',4);mdPiece(g,[[14,-82,1],[42,-86,1],[44,-56,1],[16,-52,1]],MD.steel,{lw:4,sh:[-4,-4]});mdBolt(g,22,-74,2.6,INK);mdBolt(g,36,-62,2.6,INK)}
  g.translate(0,h-4)}g.restore();g.restore();heap(g,170,24);}});
prop('sand_column',{w:420,h:450,foot:[210,405],upm:125,variants:3,shadow:[2.3,1.2],draw:(g,v)=>{const cs=[['#b8665a','#74405f'],['#6f86ae','#454f86'],['#dccba6','#9b8896'],['#7f6b98','#51457c'],['#8fa78a','#55707c']];
 const set=[[[-78,-250,-.3],[-44,-300,-.1],[70,-236,.35],[34,-310,.1],[-4,-280,0]],[[-74,-190,-.4],[72,-280,.3],[-36,-270,-.2],[36,-226,.2],[0,-318,.05]],[[74,-200,.42],[-72,-290,-.25],[40,-264,.1],[-38,-214,-.3],[2,-250,.1]]][v];
 set.forEach(([x,y,b],k)=>{const c=cs[(k+v)%5],e=[x*1.05+b*70,y];mdTube(g,[[x*.95,-16],[x*.62,-120],[x*.66+b*10,y*.66],e],38,c,{ink:6.5,rings:30,rw:3});
  // cut end with wires
  g.save();g.translate(e[0],e[1]);g.rotate(b*.9);S(g,mdOval(0,-4,21,10),...MD.cream,{lw:5});for(const q of[-10,0,9])line(g,`M${q},-6 q${q*.5},-16 ${q*1.6+4},-26`,5,{c:['#d99a4a','#b8504f','#4f6fae'][(q+10)%3],taper:0});g.restore()});
 mdPiece(g,[[-74,-142,1],[0,-130],[76,-146,1],[78,-112,1],[0,-96],[-74,-108,1]],MD.brass,{lw:6});mdBolt(g,-50,-122,5);mdBolt(g,48,-125,5);mdPiece(g,[[-14,-148,1],[16,-149,1],[18,-90,1],[-12,-88,1]],MD.steel,{lw:5});
 heap(g,226,26)}});
prop('cactus',{w:380,h:460,foot:[185,415],upm:125,variants:3,sway:.006,shadow:[1.5,.8],draw:(g,v)=>{const c=[['#74a083','#3f6c78'],['#87a574','#4d6f6f'],['#6d9c94','#3d6480']][v];
 const limbC=(p,w)=>{mdTube(g,p,w,c,{ink:6.5});const s=sample(mdPath(p,0),2);for(let i=12;i<s.length-4;i+=17){const[x,y]=s[i],q=(i/17|0)%2?1:-1;line(g,`M${x+q*w*.2},${y} l${q*7},-8`,3.4);line(g,`M${x+q*w*.5},${y+4} l${q*12},-6`,4)}};
 const H=[-270,-210,-300][v];
 if(v!=1)limbC([[0,-110],[-62,-112],[-74,-142],[-72,-196]],36);limbC([[0,-140],[v==1?66:58,-136],[v==1?78:70,-170],[v==1?74:72,v==2?-250:-214]],36);
 limbC([[0,-28],[v==1?-10:4,-120],[0,H]],62);
 // a big screw and a ring of sheet metal hold it together
 mdPiece(g,[[-40,-92,1],[40,-96,1],[42,-70,1],[-38,-66,1]],MD.brass,{lw:5.5});mdBolt(g,-24,-80,4,INK);mdBolt(g,24,-82,4,INK);
 g.save();g.translate(6,-168);g.rotate(.5);mdPiece(g,mdOval(0,0,21,20),MD.steel,{lw:5});line(g,'M-13,0 L13,0',6,{taper:0});g.restore();
 // nut as a flower
 g.save();g.translate(0,H-34);g.rotate(.2);mdPiece(g,[[-26,0,1],[-14,-22,1],[14,-22,1],[26,0,1],[14,20,1],[-14,20,1]],['#d98a86','#97507a'],{lw:5.5});S(g,mdOval(0,0,10,9),'#3a2c55',null,{lw:4});g.restore();
 heap(g,126,18)}});
// giant gear tooth, several stand in a ring
prop('gear_tooth',{w:130,h:150,foot:[65,125],upm:125,variants:2,shadow:null,mirror:true,draw:(g,v)=>{mdPiece(g,[[-32,6,1],[-26,-34],[-13,-82,1],[12,-86,1],[25,-36],[32,6,1],[0,12]],['#c3c7d6','#747a9f'],{lw:6.5,sh:[-13,-8]});line(g,'M-17,-26 L-7,-66',4,{c:'#eef0f5'});if(v)line(g,'M4,-46 L14,-34 L8,-22',3.6);line(g,'M-26,-6 Q0,4 26,-6',4.5,{taper:0})}});
// plate below: gear seen from above, with slots
flat('spike_plate',{w:660,h:660,foot:[330,330],upm:163,draw:g=>{const q=[];for(let i=0;i<40;i++){const a=i/40*TAU,r=i%4<2?304:272;q.push([Math.cos(a)*r,Math.sin(a)*r,1])}mdPiece(g,q,['#c9a67c','#98747a'],{lw:5,sh:[-10,-12]});S(g,mdOval(0,0,236,234),'#dcbb8b','#b08a80',{lw:4});
 for(let i=0;i<8;i++){const a=i/8*TAU+.2,r=i%2?176:96;g.save();g.translate(Math.cos(a)*r,Math.sin(a)*r);mdPiece(g,[[-40,-15,1],[40,-17,1],[42,14,1],[-39,16,1]],['#3b3158','#3b3158'],{lw:4.5});g.restore()}S(g,mdOval(0,0,34,33),...MD.brass,{lw:4.5});line(g,'M-20,-6 L20,6',6,{taper:0});
 for(let i=0;i<8;i++){const a=i/8*TAU+.6;mdBolt(g,Math.cos(a)*222,Math.sin(a)*222,6)}}});
// giant face looking up from the sand: ground detail, therefore soft lines
flat('buried_statue',{w:460,h:420,foot:[230,210],upm:163,draw:g=>{const ln=(d,w)=>line(g,d,w,{c:'#8d6a72'});S(g,mdPath([[-150,30],[-164,-60],[-110,-146],[0,-170],[116,-142],[164,-50],[140,50],[60,120],[-60,124]]),'#cfa57e','#b08779',{lw:0,sh:[-16,-18]});ln(mdPath([[-150,30],[-164,-60],[-110,-146],[0,-170],[116,-142],[164,-50],[140,50]],0),6);
 for(const x of[-66,62]){S(g,mdOval(x,-40,40,23),'#75566e','#5f4564',{lw:0});ln(mdOval(x,-40,42,25),4.6);S(g,mdOval(x+5,-38,14,11),'#e2c8a0',null,{lw:0})}ln('M-118,-84 Q-66,-106 -18,-74',8);ln('M20,-74 Q66,-104 116,-82',8);ln('M-4,-50 L-18,16 L18,20',6);ln('M-60,66 Q0,52 66,64',6);for(const x of[-34,-6,22,48])ln(`M${x},58 l2,18`,4);
 ln('M84,-136 L70,-104 L96,-88',4.6);for(const[x,y]of[[-118,-112],[118,-112],[-140,-10]]){g.fillStyle='#8d6a72';g.beginPath();g.ellipse(x,y,6,5,0,0,7);g.fill()}
 S(g,mdPath([[-196,60],[-120,20],[-70,54],[-10,92],[70,84],[150,10],[204,40],[170,130],[0,176],[-160,140]]),'#ecd6a4','#e0c593',{lw:0,sh:[-8,-16]})}});
// armour plate standing in the sand
{const wall=(g,w,h,v)=>{const end=w<300,n=end?1:3;mdPiece(g,[[6,0,1],[4,-h*.9,1],[w*.2,-h-14,1],[w*.34,-h-2,1],[w*.52,-h-26,1],[w*.74,-h-8,1],[w*.9,-h-20,1],[w-5,-h*.86,1],[w-7,0,1]],v==1?['#a8939c','#6a5a80']:['#b59c92','#77607c'],{lw:7,sh:[-20,-22],in(k){for(let i=1;i<n;i++)line(k,`M${w*i/n},0 L${w*i/n+(i%2?10:-8)},${-h-30}`,7,{taper:0});line(k,`M0,${-h*.52} L${w},${-h*.56}`,6,{taper:0});
  for(let i=0;i<w/52;i++)for(const y of[-22,-h*.52+20,-h*.52-26,-h+14])if((i*3+y|0)%5)mdBolt(k,26+i*52,y-(i%2)*4,4.6);
  // rust runs and a painted number
  for(let i=0;i<w/70;i++)dry(k,rr(20,w-20),rr(-h*.9,-30),rr(60,120),-1.57,rr(14,30),'#c8765c',.5);if(!end){line(k,`M${w*.42},${-h*.9} l44,-4 l-30,62`,13,{c:'#eadbb4',taper:0});line(k,`M${w*.56},${-h*.9} l36,0 l-2,28 l-32,0 l0,32 l38,-2`,13,{c:'#eadbb4',taper:0})}}});
  if(!end){mdPiece(g,[[w*.1,-h*.44,1],[w*.24,-h*.46,1],[w*.25,-h*.2,1],[w*.11,-h*.17,1]],MD.steel,{lw:5});mdBolt(g,w*.125,-h*.4,3.4,INK);mdBolt(g,w*.225,-h*.23,3.4,INK);mdPiece(g,[[w*.78,-h*.42,1],[w*.84,-h*.5,1],[w*.9,-h*.4,1],[w*.86,-h*.28,1],[w*.79,-h*.3,1]],['#4a3b5e','#4a3b5e'],{lw:5})}
  // sand blown against it
  mdPiece(g,[[-8,8,1],[-6,-22],[w*.14,-46],[w*.34,-20],[w*.6,-30],[w*.84,-58],[w+8,-20],[w+8,8,1]],sand,{lw:4.5,sh:[-4,-10]})};
block('ruin_wall',{size:[3.4,2.2,1.1],over:.3,seed:2300,side:wall,end:wall,top:(g,w,d)=>{S(g,`M0,0 L${w},0 L${w},${d} L0,${d} Z`,'#c9b0a0','#9a8090',{lw:5,sh:[-10,-14]});for(let i=1;i<5;i++)line(g,`M${w*i/5},6 L${w*i/5-8},${d-6}`,5,{taper:0});mdPiece(g,[[w*.3,d*.2],[w*.6,d*.1],[w*.8,d*.5],[w*.5,d*.8],[w*.24,d*.6]],sand,{lw:0})}})}
}
