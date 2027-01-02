// Glutfabrik: smokestacks, pipe trees, casting pits
{const ash=['#a98390','#7d5c72'];
const heap=(g,w,h=14,c=ash)=>mdPiece(g,[[-w*.56,8,1],[-w*.38,-h*.5],[-w*.1,-h],[w*.18,-h*.6],[w*.4,-h*.9],[w*.58,8,1],[w*.2,14],[-w*.24,13]],c,{lw:4.5,sh:[-4,-6]});
// the contact shadow is part of the picture, because one variant is a hole
const contact=(g,a,b,x=0)=>S(g,mdOval(x,0,a,b),'#94687a',null,{lw:0});
prop('basalt_pillar',{w:500,h:480,foot:[250,360],upm:125,variants:3,shadow:null,draw:(g,v)=>{
 if(v==2){ // hole between the plates, the sky below
  S(g,mdPath([[-186,10],[-170,-58,1],[-120,-92],[-70,-118,1],[10,-112],[84,-126,1],[140,-84],[184,-50,1],[190,14],[160,62,1],[92,92],[30,84,1],[-40,104],[-110,84,1],[-160,58]]),'#7c6076','#5c4464',{lw:6.5,sh:[-6,-8]});
  S(g,mdPath([[-160,8],[-146,-46,1],[-104,-76],[-62,-98,1],[10,-92],[76,-104,1],[120,-68],[160,-38,1],[164,12],[136,48,1],[84,72],[28,64,1],[-38,82],[-98,64,1],[-138,42]]),'#2c2f6b','#1f2153',{lw:5.5,sh:[0,-22],in(h){dry(h,-40,20,200,.1,60,'#5b55a6',.6);dry(h,60,-30,160,.2,30,'#8a6fc0',.5);h.fillStyle='#fff3cf';for(const[x,y,r]of[[-100,-20,4],[-52,-54,3],[-20,10,5],[30,-50,3.5],[72,-10,4.5],[104,24,3],[16,46,3],[-70,40,3.5],[120,-34,3]]){const p=star4(x,y,r*2.2,.2);trace(h,sample(p,1));h.fill()}}});
  // torn plates and a bent railing behind
  for(const[x,y,a]of[[-132,-30,.5],[96,-82,-.5],[146,20,.2],[-60,76,-.2]])at(g,x,y,1,h=>{h.rotate(a);mdPiece(h,[[-30,-8,1],[26,-12,1],[14,8,1],[2,2],[-16,12,1]],MD.steel,{lw:4.6,sh:[-3,-5]})});
  for(const x of[-150,-90,-26])mdTube(g,[[x,-62-(x+150)*.28],[x+4,-112-(x+150)*.26]],8,HO.iron,{ink:5});mdTube(g,[[-156,-112],[-90,-128],[-22,-146],[22,-118],[30,-92]],8,MD.rust,{ink:5});return}
 contact(g,172,62,10);const c=v?['#8a5f6c','#5a3d60']:['#a0605a','#643558'],H=v?-176:-236;
 mdPiece(g,[[-142,2,1],[-150,-40,1],[-118,-54,1],[-108,H,1],[104,H-4,1],[116,-54,1],[148,-42,1],[142,4,1],[70,34],[-60,34]],c,{lw:8,sh:[-44,-14],in(h){for(let r=0;r<10;r++){const y=H+14+r*27;line(h,`M-160,${y} Q0,${y+34} 160,${y-2}`,3.6,{c:'#4a2a50',taper:0});for(let k=-4;k<5;k++)if((k*5+r*7)%3)line(h,`M${k*34+(r%2)*17},${y+17-k*k*1.6} l1,25`,3.2,{c:'#4a2a50',taper:0})}
  S(h,`M-190,-58 Q0,-6 190,-60 L190,-26 Q0,30 -190,-24 Z`,...HO.iron,{lw:6,sh:[-20,-8]});for(const x of[-112,-70,-26,20,66,110])mdBolt(h,x,-24-x*x*.0016,5)}});
 // rim
 if(v){mdPiece(g,[[-112,H+6,1],[-84,H-26,1],[-60,H-4,1],[-20,H-34,1],[14,H-8,1],[52,H-38,1],[80,H-8,1],[108,H-20,1],[106,H+12],[0,H+34]],c,{lw:7,sh:[-10,-8]});line(g,`M-40,${H+30} L-20,${H+64} L-34,${H+92} L-8,${H+120}`,5);mdPiece(g,[[16,H+60,1],[62,H+52,1],[66,H+96,1],[20,H+102,1]],MD.steel,{lw:5});mdBolt(g,28,H+72,3,INK);mdBolt(g,54,H+86,3,INK);
  mdTube(g,[[-60,H+4],[-74,H-44],[-40,H-66]],12,HO.iron,{ink:5.5})}
 else{S(g,mdOval(-2,H,126,34),...HO.iron,{lw:7.5,sh:[-10,-9]});S(g,mdOval(-2,H-4,94,21),'#35254b',null,{lw:5});for(const[x,y,r]of[[-20,H-34,34],[34,H-58,28],[2,H-90,22]])hoPuff(g,x,y,r,.5,['#bca9b6','#8a7690']);
  // door for the ashes, slightly open
  mdPiece(g,[[-38,-150,1],[26,-154,1],[28,-88,1],[-36,-82,1]],HO.iron,{lw:6});hoMelt(g,[[22,-144,1],[34,-146,1],[35,-94,1],[24,-94,1]],{lw:4.5});for(const y of[-136,-102])mdPiece(g,[[-48,y-6,1],[-22,y-7,1],[-22,y+6,1],[-48,y+7,1]],MD.brass,{lw:4});line(g,'M-10,-118 L12,-120',6,{taper:0})}
}});
prop('charred_tree',{w:420,h:460,foot:[200,420],upm:125,variants:3,shadow:[1.7,.9],draw:(g,v)=>{const c=[['#6f7399','#434672'],['#8e6a76','#5b4163'],['#6d8792','#44597a']][v],T=(p,w)=>mdTube(g,p,w,c,{ink:6.5,rings:34,rw:3.6,cap:'butt'}),cap=(x,y,a,w)=>{g.save();g.translate(x,y);g.rotate(a);mdPiece(g,[[-w*.72,-8,1],[w*.72,-9,1],[w*.72,8,1],[-w*.72,9,1]],MD.brass,{lw:5});g.restore()};
 const F=v==1?-1:1;g.save();g.scale(F,1);
 T([[20,-196],[78,-206],[104,-238],[96,-286]],26);cap(95,-290,-.2,30);
 T([[-6,-150],[-64,-160],[-96,-190],[v==2?-132:-98,v==2?-196:-246]],24);if(v==2)cap(-136,-196,-1.5,28);else cap(-98,-250,.05,28);
 T([[10,2],[4,-90],[16,-180],[2,-262],[v==2?-34:-10,-318]],40);cap(v==2?-37:-12,-324,-.4,46);cap(7,-118,0,46);
 g.restore();
 // valve wheel as the only blossom
 g.save();g.translate(12*F,-172);g.rotate(.3);for(let k=0;k<5;k++){g.rotate(TAU/5);mdTube(g,[[0,0],[0,-22]],7,MD.red,{ink:4})}S(g,mdOval(0,0,27,26).replace(' Z',' Z'),'rgba(0,0,0,0)',null,{lw:7});mdBolt(g,0,0,7,'#e9a08c');g.restore();
 // leaking joint, patch of rope
 for(const y of[-62,-53,-44])line(g,`M-18,${y} Q6,${y+7} 30,${y-1}`,6,{c:'#e6dcc6'});
 hoPuff(g,(v==2?-50:-16)*F,-352,20,.5,['#bca9b6','#8a7690']);hoPuff(g,98*F,-316,14,.5,['#bca9b6','#8a7690']);heap(g,110,16)}});
prop('lava_pool',{w:480,h:330,foot:[240,190],upm:125,variants:1,frames:4,fps:3,shadow:null,mirror:true,draw:(g,v,f)=>{seed=4000+f%3*50;contact(g,196,140);
 mdPiece(g,mdOval(0,4,184,132),HO.iron,{lw:8,sh:[-8,-20]});S(g,mdOval(0,-12,178,122),...MD.steel,{lw:6,sh:[-10,-10]});for(let i=0;i<14;i++){const a=i/14*TAU+.1;mdBolt(g,Math.cos(a)*163,-12+Math.sin(a)*110,5)}
 S(g,mdOval(0,-8,148,96),HO.hot,'#d98a2b',{lw:6.5,sh:[0,-14],in(h){h.fillStyle=HO.white;for(const[x,y,a,b]of[[-50,10,54,14],[60,-34,44,11],[40,44,50,12]]){h.beginPath();h.ellipse(x+f*3,y,a,b,.1,0,7);h.fill()}
  for(const[x,y,r]of[[-86,-34,36],[10,-4,42],[92,18,34],[-40,52,32],[40,-66,28]])mdPiece(h,[[x-r,y+Math.sin(f*1.6+x)*2,1],[x-r*.4,y-r*.5,1],[x+r*.6,y-r*.44,1],[x+r,y+r*.1,1],[x+r*.3,y+r*.5,1],[x-r*.6,y+r*.46,1]],['#3b3358','#282248'],{lw:4,sh:[-4,-5]})}});
 const q=[3,8,12,5][f];hoMelt(g,mdOval(-16,-34,q+4,q),{lw:4});hoMelt(g,mdOval(66,52-8,15-q*.6,12-q*.5),{lw:4});
 // pouring lip and crane hook
 mdPiece(g,[[126,58,1],[176,84,1],[150,112,1],[104,88,1]],HO.iron,{lw:6});}});
// broken conveyor, lies flat on the ground without blocking anyone
flat('siege_remains',{w:760,h:420,foot:[380,210],upm:163,draw:g=>{g.save();g.rotate(-.1);const L={lw:3.4,sh:[-6,-8]};
 mdPiece(g,[[-330,-96,1],[90,-104,1],[130,-60,1],[100,-10],[134,30,1],[86,88,1],[-326,92,1]],['#8b6476','#6f4e68'],L);
 mdPiece(g,[[-310,-66,1],[84,-74,1],[108,-44,1],[82,-8],[110,26,1],[70,60,1],[-306,64,1]],['#6e5570','#594463'],L);for(let x=-280;x<80;x+=44)line(g,`M${x},-64 l${rr(-6,6)},124`,5,{c:'#4f3b5c'});
 for(const x of[-318,-150,20])for(const y of[-82,78])mdBolt(g,x,y,5.5,'#c9a7a4');
 // belt torn off, rolled up
 mdPiece(g,[[150,-40,1],[250,-70],[330,-40],[336,40],[262,76],[170,66,1],[196,10]],['#6e5570','#594463'],L);for(const r of[1,.66,.34])line(g,mdOval(270,4,52*r,54*r).replace(' Z',''),5,{c:'#4f3b5c'});
 for(const[x,y,a]of[[-90,-20,.3],[10,20,-.4],[190,120,.2]]){g.save();g.translate(x,y);g.rotate(a);mdPiece(g,[[-34,-22,1],[32,-26,1],[36,18,1],[-30,24,1]],['#a8848c','#82627a'],L);line(g,'M-22,-10 L24,8',4,{c:'#6f4e68'});g.restore()}g.restore()}});
// pale steel bridge: deck seen from above, walking direction up and down
flat('stone_bridge',{w:860,h:960,foot:[430,480],upm:163,draw:g=>{const W=400,Hh=440;mdPiece(g,[[-W,-Hh,1],[W-6,-Hh+6,1],[W,Hh-4,1],[-W+4,Hh,1]],['#dcd6dc','#a9a0bb'],{lw:6,sh:[-10,-14],wob:3,in(h){for(let r=0;r<6;r++){const y=-Hh+r*147;if(r)line(h,`M${-W-10},${y} L${W+10},${y+rr(-5,5)}`,6,{taper:0,c:'#6f6a93'});for(let k=0;k<26;k++){const x=rr(-W+60,W-60),z=y+rr(20,130);line(h,`M${x-9},${z} l18,${R()<.5?-12:12}`,5,{c:'#bdb5c6'})}for(const x of[-W+66,W-66])for(const q of[26,120])mdBolt(h,x,y+q,6)}
  for(const[x,y]of[[-150,-120],[170,210]]){S(h,mdOval(x,y,60,34,.3),'#a58a9c',null,{lw:0})}}});
 // side beams with yellow and dark hazard paint, worn off
 for(const s of[-1,1]){const x=s*(W-20);mdPiece(g,[[x-24,-Hh-14,1],[x+24,-Hh-10,1],[x+26,Hh+10,1],[x-22,Hh+14,1]],['#a9adc6','#6f7599'],{lw:6.5,sh:[-9,-6],wob:2.4});for(let y=-Hh+30;y<Hh-20;y+=88)mdBolt(g,x,y,7)}
 mdPiece(g,[[60,-60,1],[190,-70,1],[196,40,1],[66,48,1]],['#c3a9ac','#967a92'],{lw:5});for(const[x,y]of[[78,-46],[176,-54],[180,26],[82,32]])mdBolt(g,x,y,5,INK)}});
// both banks of the casting channel, open in the middle
flat('lava_bank',{w:3340,h:640,foot:[1670,320],upm:163,draw:g=>{for(const s of[-1,1]){const p=[],q=[];for(let i=0;i<=30;i++){const x=-1630+i*108.7;p.push([x,s*(206+Math.sin(i*1.9)*7)]);q.push([x,s*(286+Math.sin(i*2.7+s)*9+(i%4==0?-8:0)),i%3==0?1:0])}const d=p.concat(q.reverse());mdPiece(g,d,s<0?['#8f92b0','#636890']:['#7f83a6','#575c86'],{lw:7.5,sh:[-4,s<0?-26:-14],wob:2.5,in(h){for(let i=1;i<15;i++){const x=-1630+i*217+rr(-16,16);line(h,`M${x},${s*190} l${rr(-8,8)},${s*120}`,6,{taper:0});mdBolt(h,x-20,s*250,6);mdBolt(h,x+22,s*248,6)}for(let i=0;i<7;i++){const x=rr(-1500,1500);dry(h,x,s*250,rr(90,160),0,34,'#c98a5a',.6)}}});
  // yellow light caught on the inner edge
  for(let i=0;i<15;i++){const x=-1560+i*217;line(g,`M${x-90},${s*214} Q${x},${s*218} ${x+rr(50,90)},${s*214}`,7,{c:'#f0c469'})}}}});
}
