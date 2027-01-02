// Der Schmiedemeister: mini-boss. Carries his own anvil on his back and never agrees which hammer is the better one.
creature('infernal_smith',{w:860,h:640,foot:[420,560],upm:128,seed:961,lw:1.35,shadow:[2.7,1.1],draw:(g,i)=>{const P=mdStep(i,8,100,24,34),y=P.bob*1.6,skin=['#b9694f','#6f3d55'],skinF=['#8d5150','#56315a'],iron=HO.iron;
 const hammer=(x,y,a,k,far)=>{g.save();g.translate(x,y);g.rotate(a);mdTube(g,[[0,54],[0,-112]],14,MD.wood,{ink:6});if(k)mdPiece(g,[[-58,-158,1],[54,-162,1],[60,-104,1],[-54,-100,1]],far?HO.iron:MD.steel,{lw:7,sh:[-10,-16],in(h){line(h,'M-36,-164 L-34,-96',4.5,{taper:0});line(h,'M36,-166 L40,-98',4.5,{taper:0})}});else{mdPiece(g,[[-40,-150,1],[18,-152,1],[74,-126,1],[20,-106,1],[-38,-104,1]],MD.brass,{lw:7,sh:[-8,-14]});hoMelt(g,[[46,-142,1],[74,-127,1],[48,-113,1]],{lw:4.5})}mdPiece(g,[[-12,-100,1],[12,-101,1],[11,-84,1],[-11,-83,1]],MD.red,{lw:4});g.restore()};
 mdLeg(g,[34,-118+y],[P.far[0]*.9+8,P.far[1]-14,P.far[2]*.4],{l:62,c:['#4b507c','#2f3261'],w:[32,28,24],knob:24,shoe:mdShoe(92,44,MD.dark)});
 // far arm
 {const sx=92,sy=-262+y,hx=158+P.s*18,hy=-196+y-P.s*18,k=joint([sx,sy],[hx,hy],70,-1);hammer(hx,hy,.38-P.s*.12,0,1);limb(g,[sx,sy],k,[hx,hy],[32,34,22],...skinF,{lw:6});mdPiece(g,mdOval(hx,hy,26,24),HO.soot,{lw:6})}
 mdLeg(g,[-42,-118+y],[P.near[0]*.9-6,P.near[1],P.near[2]*.4],{l:62,c:iron,w:[35,31,27],knob:27,shoe:mdShoe(102,48,MD.dark)});
 g.save();g.translate(0,y);g.rotate(.05+P.s*.04);
 // anvil strapped to the back
 g.save();g.translate(-112,-318);g.rotate(-.5+P.s*.03);mdPiece(g,[[-128,-44,1],[-70,-58,1],[92,-62,1],[96,-18,1],[40,-4,1],[30,30,1],[64,54,1],[62,76,1],[-58,80,1],[-60,58,1],[-26,34,1],[-36,0,1],[-84,-10]],['#71789e','#3f4674'],{lw:8,sh:[-16,-20],in(h){line(h,'M-110,-40 L90,-48',7,{c:'#b9c0d8',taper:0});line(h,'M-10,-20 L4,-2 L-4,14',4)}});for(const[a,b]of[[-20,-52],[12,-54],[38,-55]])line(g,`M${a},${b} l6,16`,4,{taper:0});g.restore();
 // body
 mdPiece(g,[[-92,-120],[-124,-206],[-112,-288],[-60,-330],[50,-330],[112,-290],[120,-200],[86,-112],[0,-92]],skin,{lw:8,sh:[-28,-18]});
 // apron, burnt at the edge
 mdPiece(g,[[-58,-276,1],[74,-282,1],[98,-176],[88,-88],[72,-60,1],[54,-82,1],[30,-52,1],[10,-74,1],[-18,-50,1],[-40,-76,1],[-64,-58,1],[-86,-130],[-82,-190]],['#8b6a5c','#56384f'],{lw:7,sh:[-20,-16],in(h){line(h,'M-44,-262 L66,-268',3.6,{c:'#d9b58a'});mdPiece(h,[[-10,-146,1],[52,-150,1],[50,-104,1],[-8,-100,1]],['#a07c66','#67455a'],{lw:4.5});line(h,'M-8,-134 L50,-138',3,{c:'#d9b58a'})}});
 mdTube(g,[[6,-142],[10,-172]],8,MD.steel,{ink:5});mdTube(g,[[30,-144],[38,-176]],8,MD.brass,{ink:5});
 mdTube(g,[[-90,-312],[-30,-250],[60,-178]],15,MD.dark,{ink:6});mdPiece(g,[[-46,-274,1],[-16,-278,1],[-12,-250,1],[-42,-246,1]],MD.brass,{lw:5});
 // head: low between the shoulders
 g.save();g.translate(44,-322);g.rotate(-P.s*.05);
 mdPiece(g,[[-58,24],[-66,-26],[-44,-66],[8,-78],[52,-58],[66,-16],[54,28],[0,40]],skin,{lw:7,sh:[-12,-12]});
 // leather cap with a spark hole
 mdPiece(g,[[-70,-22,1],[-62,-64],[-20,-94],[28,-88],[62,-50],[68,-26,1],[0,-38]],HO.plum,{lw:6.5,sh:[-10,-12]});for(const x of[-44,-16,16,44])mdBolt(g,x,-38+Math.abs(x)*.2-4,3);hoMelt(g,mdOval(-22,-72,8,6),{lw:4});
 // welding goggles, one pushed up
 mdTube(g,[[-64,-8],[0,-14],[66,-10]],9,MD.dark,{ink:5});mdLens(g,40,-12,17,MD.brass,{c:'#ffb52e',h:'#fff3c0',lid:1.25,lid2:.6});mdLens(g,0,-10,17,MD.brass,{c:'#ffb52e',h:'#fff3c0',lid:1.05,lid2:.5});
 mdPiece(g,[[18,6],[32,2],[40,16],[26,24],[14,18]],skin,{lw:5,sh:[-4,-5]});
 // beard of chains and wire
 mdPiece(g,[[-62,10,1],[-30,26],[8,24],[24,30],[40,22],[66,10,1],[70,56],[52,84,1],[42,66,1],[24,102,1],[10,76,1],[-10,104,1],[-24,74,1],[-44,88,1],[-62,52]],['#c9c2c6','#85789c'],{lw:6.5,sh:[-10,-14],in(h){for(const x of[-46,-28,-8,12,30,50])line(h,`M${x},28 q${x*.1},24 ${x*.05-2},52`,4,{taper:0})}});line(g,'M2,40 Q22,32 44,38',7,{taper:0});
 g.restore();g.restore();
 // near arm with the big hammer
 {const sx=-94,sy=-268+y,hx=-116-P.s*20,hy=-136+y+P.s*10,k=joint([sx,sy],[hx,hy],78,1);hammer(hx,hy,Math.PI+.62+P.s*.1,1);limb(g,[sx,sy],k,[hx,hy],[40,42,28],...skin,{lw:7,sh:[-10,-12]});mdPiece(g,[[sx-44,sy+22],[sx-46,sy-26],[sx,sy-50],[sx+44,sy-24],[sx+40,sy+22],[sx-2,sy+30]],HO.iron,{lw:6.5,sh:[-10,-12]});mdBolt(g,sx-18,sy-6,4.5);mdBolt(g,sx+18,sy-8,4.5);mdPiece(g,mdOval(hx,hy,32,30),HO.soot,{lw:6.5});for(const d of[-1,0,1])line(g,`M${hx+4},${hy+d*13} l22,2`,4.5,{taper:0})}
}});
