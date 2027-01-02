// Der Sphinxkoloss: the head of a buried giant robot walks on its two hands. Sand still runs out of it.
creature('sphinx_golem',{w:760,h:560,foot:[370,490],upm:118,seed:861,lw:1.35,shadow:[2.7,1.1],draw:(g,i)=>{const t=i/8,a=t*TAU,s=Math.sin(a),b=-Math.abs(Math.cos(a))*12,c=['#d4b07c','#94686f'],cf=['#a98379','#6f4c6a'],blue=['#4f6fae','#33407c'];
 const hand=(far,ph)=>{const q=runFoot(t+ph,120,52),x=(far?122:-104)+q[0],y=q[1]-4-(far?16:0),k=far?cf:c,sh=[far?84:-96,-214+b];
  const el=joint(sh,[x,y-54],far?96:104,far?-1:1);limb(g,sh,el,[x,y-50],far?[26,30,24]:[32,36,28],k[0],k[1],{lw:5.5,sh:[-8,-10]});S(g,mdOval(el[0],el[1],far?30:35,far?28:33),MD.steel[0],MD.steel[1],{lw:5,sh:[-7,-7]});mdBolt(g,el[0],el[1],6);
  g.save();g.translate(x,y);g.rotate(q[2]*.28);mdPiece(g,[[-44,-44,1],[38,-48,1],[44,-62,1],[-50,-60,1]],MD.brass,{lw:5});
  for(const[fx,l]of[[46,40],[22,50],[-4,52],[-30,46]])mdPiece(g,[[fx-16,-46],[fx+10,-46],[fx+l*.4+6,-22],[fx+l*.4+4,2,1],[fx+l*.4-20,3,1],[fx-14,-18]],k,{lw:5,sh:[-6,-6],in(h){line(h,`M${fx-20},-26 L${fx+30},-28`,3,{taper:0})}});
  mdPiece(g,[[-46,-50],[-30,-66],[30,-66],[46,-46],[30,-32],[-36,-32]],k,{lw:5,sh:[-6,-8]});g.restore()};
 hand(true,.5);
 g.save();g.translate(0,b);g.rotate(s*.055);
 // broken neck with cables
 for(const[x,l,k]of[[-50,58,MD.red],[-16,80,MD.blue],[18,64,MD.violet],[46,48,MD.red]])mdTube(g,[[x,-130],[x+s*6,-110],[x-s*12,-130+l]],11,k,{ink:5});
 mdPiece(g,[[-78,-148],[74,-152],[62,-118,1],[36,-124],[22,-104,1],[-8,-120],[-34,-100,1],[-50,-120],[-72,-112,1]],MD.dark,{lw:6});
 // headdress behind
 mdPiece(g,[[-124,-138,1],[-146,-240],[-118,-344],[-40,-398],[50,-394],[112,-346],[134,-240],[120,-146,1],[70,-140],[-70,-132]],blue,{lw:7.5,sh:[-26,-18],in(h){for(let k=0;k<9;k++){const y=-392+k*34;line(h,`M-170,${y+50} Q-60,${y-6} -30,${y-14}`,13,{c:'#e6d4ac',taper:0,heavy:0});line(h,`M160,${y+46} Q100,${y} 60,${y-14}`,13,{c:'#e6d4ac',taper:0,heavy:0})}}});
 // face
 mdPiece(g,[[-62,-160],[-82,-230],[-74,-318],[-30,-348],[50,-350],[96,-318],[104,-236],[90,-164],[56,-136],[-24,-134]],c,{lw:6.5,sh:[-20,-18],in(h){dry(h,-30,-280,70,-1.4,26,'#f0d9a8',.5)}});
 mdPiece(g,[[-82,-322,1],[14,-340],[104,-326,1],[102,-298,1],[14,-312],[-82,-294,1]],MD.brass,{lw:5.5});for(const x of[-58,-18,62])mdBolt(g,x,-312+Math.abs(x-14)*.06,4);
 // small mast on the brow
 mdTube(g,[[18,-330],[20,-372],[42,-392+s*4]],10,MD.brass,{ink:5});mdBolt(g,46,-396+s*4,9,'#e0785a');
 // eyes, one of them dead
 mdPiece(g,[[-40,-262],[-18,-280],[16,-276],[26,-254],[-6,-244]],['#2b2350','#2b2350'],{lw:5});mdPiece(g,[[48,-256],[62,-278],[90,-276],[98,-256],[74,-246]],['#2b2350','#2b2350'],{lw:5});
 mdEye(g,2,-261,11);line(g,'M62,-268 L86,-254',5,{c:'#a3abc2',taper:0});line(g,'M84,-270 L66,-252',5,{c:'#a3abc2',taper:0});
 line(g,'M-48,-284 Q-16,-298 32,-272',10,{taper:0});line(g,'M44,-274 Q70,-298 100,-284',9,{taper:0});
 // nose broken off: gear inside
 mdPiece(g,[[26,-246,1],[50,-248,1],[62,-208],[44,-196,1],[36,-204],[18,-198,1]],['#3a2c55','#3a2c55'],{lw:5});S(g,mdOval(39,-216,11,11),...MD.brass,{lw:3.6,sh:[-3,-3]});mdBolt(g,39,-216,2.6,INK);
 // mouth like a hatch
 mdPiece(g,[[-30,-182,1],[78,-188,1],[72,-154,1],[-20,-150,1]],MD.steel,{lw:5.5,sh:[-6,-8]});for(const x of[-8,14,36,58])line(g,`M${x-3},-184 L${x},-152`,4.5,{taper:0});line(g,'M-28,-167 L76,-172',4,{taper:0});
 // cracks and a plate
 line(g,'M-74,-214 L-52,-202 L-58,-184 L-40,-172',4);line(g,'M-56,-202 L-40,-210',3);mdPiece(g,[[-74,-262,1],[-50,-266,1],[-48,-236,1],[-72,-232,1]],MD.steel,{lw:4,sh:[-4,-4]});mdBolt(g,-66,-254,2.6,INK);mdBolt(g,-56,-242,2.6,INK);
 // sand on top, running down
 mdPiece(g,[[-90,-366],[-62,-392],[-18,-406],[10,-398],[-10,-384],[-26,-366,1],[-40,-376],[-52,-340,1],[-66,-364]],['#f0dcae','#cfa982'],{lw:4.6,sh:[-5,-7]});for(let k=0;k<7;k++){const y=-330+((k*37+i*26)%210);g.fillStyle='#f0dcae';g.beginPath();g.ellipse(-112+Math.sin(k*2)*9,y,4,6,0,0,7);g.fill()}
 g.restore();hand(false,0)}});
