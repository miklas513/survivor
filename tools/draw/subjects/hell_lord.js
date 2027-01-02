// Der Ofenfürst: the furnace of the factory got up and left. Chimneys are his horns, the fire door his mouth.
{const iron=['#666b94','#373b6b'],ironF=['#4a4e7c','#2c2f5e'],brick=['#a9584e','#652f52'];
// n,f feet; y,r body; hn,hf hands; o mouth 0..1; h fire on the chimneys
const pose=i=>{if(i<8){const P=mdStep(i,8,104,24,46);return{n:P.near,f:P.far,y:P.bob*1.8,r:P.s*.04,hn:[-150-P.s*34,-132+P.s*14],hf:[168+P.s*30,-150-P.s*14],o:.35+.1*P.c,h:.55,w:P.s}}
 return{8:{n:[-62,0,0],f:[58,0,0],y:8,r:-.07,hn:[-196,-250],hf:[170,-180],o:.3,h:.6,w:-.4},9:{n:[-76,0,0],f:[66,0,0],y:14,r:-.15,hn:[-150,-470],hf:[186,-230],o:.75,h:1,w:-1},10:{n:[-92,0,.25],f:[92,0,0],y:40,r:.24,hn:[196,-58],hf:[190,-150],o:.9,h:.8,w:1,hit:1},11:{n:[-74,0,0],f:[74,0,0],y:20,r:.12,hn:[120,-110],hf:[180,-150],o:.4,h:.5,w:.4},
 12:{n:[-72,0,0],f:[64,0,0],y:30,r:.1,hn:[-190,-190],hf:[170,-130],o:.2,h:.8,w:-.3},13:{n:[-116,0,.2],f:[70,0,0],y:64,r:.3,hn:[-206,-130],hf:[176,-70],o:.1,h:1.25,w:-.8},14:{n:[-150,-16,.8],f:[130,0,0],y:46,r:.46,hn:[-220,-250],hf:[40,-120],o:.9,h:1.3,w:1.3,rush:1},15:{n:[-82,0,0],f:[82,0,0],y:24,r:.14,hn:[-160,-160],hf:[180,-150],o:.4,h:.7,w:.4},
 16:{n:[-58,0,0],f:[56,0,0],y:4,r:-.04,hn:[-208,-260],hf:[206,-270],o:.5,h:.9,w:.1,m:.4},17:{n:[-64,0,0],f:[62,0,0],y:-4,r:-.1,hn:[-212,-420],hf:[222,-430],o:1,h:1.35,w:-.3,m:1},18:{n:[-72,0,0],f:[74,0,0],y:22,r:.1,hn:[-220,-210],hf:[252,-250],o:1,h:1.1,w:.6,m:1,wave:1},19:{n:[-60,0,0],f:[60,0,0],y:8,r:.02,hn:[-170,-170],hf:[190,-190],o:.5,h:.6,w:.2,m:.3}}[i]};
creature('hell_lord',{w:1000,h:800,foot:[450,690],upm:124,frames:20,clips:{walk:[0,8],blow:[8,4],charge:[12,4],cast:[16,4]},seed:971,lw:1.35,shadow:[3.1,1.4],draw:(g,i)=>{const P=pose(i),piv=[0,-130+P.y],up=(x,y)=>{const q=rot(x,y+130,P.r);return[q[0]+piv[0],q[1]+piv[1]]};
 // hand: three fire tongs
 const claw=(h,a,k)=>{g.save();g.translate(h[0],h[1]);g.rotate(a);const open=P.m?.42:.12;for(const s of[-1,0,1])grp(g,0,0,0,0,s*(open+.34),()=>mdPiece(g,[[10,-15],[42,-20+s*3],[78,-8,1],[46,8],[10,14]],k,{lw:5.5,sh:[-4,-7]}));mdPiece(g,mdOval(0,0,31,29),k,{lw:6.5});mdBolt(g,0,0,6);if(P.m){const r=26*P.m;S(g,mdOval(64,0,r,r*.9,i),'#c48cfa','#7a3fc4',{lw:5,sh:[-5,-6]});line(g,mdOval(64,0,r*1.5,r*1.3,i).replace(' Z',''),6,{c:'#d9b4ff'})}g.restore()};
 const arm=(s,h,far)=>{const k=joint(s,h,96,far?-1:1),c=far?ironF:iron;mdTube(g,[s,k],far?42:50,c,{ink:7,rings:26,rw:4});mdTube(g,[k,h],far?32:38,c,{ink:7});mdPiece(g,mdOval(k[0],k[1],far?31:36,far?30:34),MD.brass,{lw:6.5});mdBolt(g,k[0],k[1],7);claw(h,Math.atan2(h[1]-k[1],h[0]-k[0]),far?ironF:HO.pale)};
 mdLeg(g,[46,-118+P.y],[P.f[0]+12,P.f[1]-14,P.f[2]*.4],{l:62,c:ironF,w:[38,34,32],knob:30,kc:MD.brass,shoe:mdShoe(110,50,HO.soot)});
 arm(up(108,-318),P.hf,1);
 mdLeg(g,[-50,-118+P.y],[P.n[0]-10,P.n[1],P.n[2]*.4],{l:64,c:iron,w:[42,38,36],knob:34,kc:MD.brass,shoe:mdShoe(120,54,HO.soot)});
 g.save();g.translate(piv[0],piv[1]);g.rotate(P.r);g.translate(0,130);
 // chimneys bent like horns
 const horn=(s,x,far)=>{const c=far?brick.map((_,k)=>['#8a474d','#52284f'][k]):brick,p=[[x,-372],[x+s*52,-404],[x+s*64,-462],[x+s*40,-512]];if(P.h>.5)mdFlame(g,x+s*36,-512,44*Math.min(1.15,P.h+.2),88*P.h,i+(far?2:0),{lw:5.5});else hoPuff(g,x+s*36,-530,20,.4);mdTube(g,p,46,c,{ink:7.5,rings:15,rw:4,cap:'butt'});g.save();g.translate(x+s*38,-510);g.rotate(-s*.4);mdPiece(g,[[-34,-14,1],[34,-16,1],[32,10,1],[-32,12,1]],far?ironF:iron,{lw:6.5});g.restore()};
 horn(1,66,1);
 // furnace body
 mdPiece(g,[[-112,-96,1],[-132,-190],[-130,-300],[-106,-370],[-50,-402],[60,-404],[112,-370],[134,-300],[134,-190],[112,-94,1],[0,-82]],brick,{lw:9,sh:[-34,-20],in(h){
  for(let r=0;r<12;r++){const y=-396+r*27;line(h,`M-150,${y} Q0,${y+14} 150,${y}`,3.4,{taper:0,c:'#4d2750'});for(let k=-4;k<5;k++)if((k*7+r*5)%3)line(h,`M${k*36+(r%2)*18},${y+13-Math.abs(k)*1.5} l1,25`,3,{taper:0,c:'#4d2750'})}
  for(const[x,y]of[[-94,-330],[82,-342],[-100,-150],[100,-170]])S(h,`M${x-17},${y-10} L${x+17},${y-8} L${x+17},${y+13} L${x-17},${y+11} Z`,'#c9785f',null,{lw:3});
  for(const y of[-364,-112])S(h,`M-170,${y} Q0,${y+24} 170,${y} L170,${y+28} Q0,${y+52} -170,${y+28} Z`,...iron,{lw:6,sh:[-16,-8]})}});
 for(const x of[-96,-58,-18,24,66,102]){mdBolt(g,x,-340-Math.abs(x)*.1,4.5);mdBolt(g,x,-88-Math.abs(x)*.11,4.5)}
 // mouth: fire door with teeth of the grate
 const o=P.o,t=-236-o*10,b=-142+o*26;mdPiece(g,[[-74,t-20,1],[94,t-26,1],[104,(t+b)/2],[88,b+18,1],[-66,b+20,1],[-84,(t+b)/2]],iron,{lw:7.5,sh:[-10,-12]});
 S(g,mdPath([[-56,t,1],[78,t-6,1],[84,(t+b)/2],[72,b,1],[-50,b+2,1],[-64,(t+b)/2]]),'#3a1f45',null,{lw:6,in(h){mdFlame(h,10,b+8,122,(b-t)*(.9+o*.35),i,{lw:4.5});if(o>.8){h.fillStyle=HO.white;h.globalAlpha=.85;h.beginPath();h.ellipse(10,b-8,48,20,0,0,7);h.fill();h.globalAlpha=1}}});
 for(const[x,l]of[[-38,24],[-8,30],[24,27],[56,24]]){mdPiece(g,[[x-14,t-6,1],[x+14,t-7,1],[x+2,t+l,1]],HO.pale,{lw:5,sh:[-4,-4]});mdPiece(g,[[x-10,b+6,1],[x+16,b+5,1],[x+3,b-l*.8,1]],HO.pale,{lw:5,sh:[-4,-4]})}
 // eyes: two inspection windows, under heavy brows
 const ec=P.m?'#c07aff':'#ffb52e',eh=P.m?'#f2e0ff':'#fff3c0';for(const[x,y]of[[-34,-292],[54,-296]]){mdPiece(g,[[x-32,y-20,1],[x+32,y-22,1],[x+30,y+20,1],[x-30,y+20,1]],MD.brass,{lw:6});mdPiece(g,[[x-21,y-11,1],[x+21,y-12,1],[x+19,y+11,1],[x-19,y+11,1]],['#291e48','#291e48'],{lw:4});mdEye(g,x+4,y,10,ec,eh)}
 mdPiece(g,[[-82,-328,1],[8,-306,1],[4,-290,1],[-84,-308,1]],ironF,{lw:6});mdPiece(g,[[20,-306,1],[104,-332,1],[106,-312,1],[24,-290,1]],ironF,{lw:6});
 // pressure gauge as order of merit, patched side
 S(g,mdOval(-104,-236,21,21),...MD.brass,{lw:5});S(g,mdOval(-103,-236,13,13),...MD.cream,{lw:3});line(g,`M-103,-236 l${8*P.h},${-9}`,3.6,{c:'#b8404a',taper:0});
 mdPiece(g,[[84,-150,1],[122,-154,1],[120,-118,1],[86,-114,1]],MD.steel,{lw:5,sh:[-5,-5]});mdBolt(g,94,-142,3,INK);mdBolt(g,112,-126,3,INK);
 horn(-1,-62,0);
 // small crooked crown of pokers between the horns
 mdPiece(g,[[-44,-396,1],[-50,-436,1],[-22,-414,1],[2,-448,1],[22,-414,1],[52,-438,1],[48,-396,1],[0,-388]],MD.brass,{lw:6.5,sh:[-7,-10]});
 g.restore();
 const sn=up(-112,-312);arm(sn,P.hn,0);mdPiece(g,[[sn[0]-50,sn[1]+24],[sn[0]-50,sn[1]-28],[sn[0]-4,sn[1]-52],[sn[0]+44,sn[1]-28],[sn[0]+44,sn[1]+22],[sn[0]-4,sn[1]+34]],iron,{lw:7.5,sh:[-12,-14]});for(const x of[-26,20])mdPiece(g,[[sn[0]+x-12,sn[1]-34,1],[sn[0]+x-4,sn[1]-70,1],[sn[0]+x+14,sn[1]-36,1]],HO.pale,{lw:5.5,sh:[-4,-4]});
 if(P.hit){for(let k=0;k<7;k++){const a=-2.95+k*.46;line(g,`M${250+Math.cos(a)*40},${-10+Math.sin(a)*26} L${250+Math.cos(a)*(88+k%2*26)},${-10+Math.sin(a)*(74+k%2*26)}`,12,{c:k%2?HO.white:INK})}}
 if(P.rush)for(const[y,l]of[[-330,120],[-260,150],[-60,130]])line(g,`M${-190-l},${y} L-200,${y+4}`,9,{c:HO.white});
}})}
