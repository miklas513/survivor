// Schmelzritter: elite. A casting ladle full of molten metal is his helmet and it spills.
creature('hell_knight',{w:640,h:580,foot:[300,520],upm:160,seed:951,lw:1.5,shadow:[1.7,.8],draw:(g,i)=>{const P=mdStep(i,8,104,26,18),c=HO.pale,y=P.bob*1.3,cf=['#7f86a8','#4d5482'];
 // torn cloak
 {const w=P.s*12;mdPiece(g,[[-30,-262+y,1],[10,-262+y,1],[-10,-100],[-46-w,-40,1],[-66-w,-66],[-88-w,-34,1],[-104-w,-70],[-128-w,-52,1],[-96,-170]],HO.plum,{lw:6,sh:[-8,-18]})}
 mdLeg(g,[18,-122+y],[P.far[0]+8,P.far[1]-10,P.far[2]*.6],{l:64,c:cf,w:[21,18,14],knob:18,shoe:mdShoe(62,30,HO.soot)});
 // far arm
 mdTube(g,[[52,-232+y],[92,-196+y+P.s*8],[124,-206+y+P.s*16]],22,cf,{ink:5.5});mdPiece(g,mdOval(134,-208+y+P.s*16,18,17),HO.soot,{lw:5});
 mdLeg(g,[-26,-122+y],[P.near[0]-6,P.near[1],P.near[2]*.6],{l:64,c,w:[23,20,16],knob:20,shoe:mdShoe(68,34,HO.soot)});
 g.save();g.translate(0,y);g.rotate(.06+P.s*.045);
 mdPiece(g,[[-50,-120],[-70,-190],[-74,-244],[-40,-264],[44,-264],[76,-242],[68,-188],[46,-118],[0,-108]],c,{lw:7,sh:[-20,-14],in(h){line(h,'M4,-264 Q12,-190 2,-110',4.5,{taper:0});line(h,'M-74,-196 Q0,-176 74,-198',4.5,{taper:0});line(h,'M-60,-160 Q0,-142 60,-162',4.5,{taper:0})}});
 // drips burnt into the chest
 hoMelt(g,[[-34,-262],[30,-262],[28,-226],[18,-206],[10,-228],[-2,-226],[-10,-188],[-20,-226],[-32,-234]],{lw:4.6});
 mdPiece(g,[[-58,-138,1],[56,-142,1],[58,-118,1],[-56,-114,1]],MD.brass,{lw:5});for(const x of[-34,0,34])mdPiece(g,[[x-20,-120,1],[x+20,-121,1],[x+16,-74,1],[x,-62,1],[x-17,-74,1]],x?HO.iron:HO.plum,{lw:5});
 // ladle
 g.save();g.translate(10,-262);g.rotate(.05-P.s*.06);
 mdTube(g,[[-56,-72],[-86,-112],[-70,-146],[-36,-140]],9,HO.iron,{ink:5});
 mdPiece(g,[[-48,12],[-62,-92,1],[74,-100,1],[56,8],[4,20]],HO.iron,{lw:7,sh:[-20,-12],in(h){S(h,'M-90,-84 L100,-92 L100,-72 L-90,-64 Z',...MD.steel,{lw:4.5});for(const x of[-44,-12,22,52])mdBolt(h,x,-76-x*.04,3.2)}});
 mdPiece(g,[[62,-104,1],[106,-110,1],[72,-66,1]],HO.iron,{lw:6});
 const w=Math.sin(P.a*2)*5;hoMelt(g,[[-64,-94],[-52,-116+w],[-20,-126],[18,-118-w],[54,-128+w],[92,-114],[112,-106],[104,-92],[100,-60+w],[92,-88],[60,-90],[50,-64-w],[40,-90],[-14,-86],[-24,-56+w],[-36,-86]],{lw:6,in(h){h.fillStyle=HO.white;h.globalAlpha=.85;h.beginPath();h.ellipse(0,-112,40,6,0,0,7);h.fill();h.globalAlpha=1}});
 hoDrop(g,101,-34+((i%4)*16),8);
 mdPiece(g,[[-20,-42,1],[58,-48,1],[56,-26,1],[-18,-20,1]],['#291e48','#291e48'],{lw:5});mdEye(g,8,-33,8.5,'#ffb52e','#fff3c0');mdEye(g,38,-36,8.5,'#ffb52e','#fff3c0');for(const x of[2,16,30])line(g,`M${x},-12 L${x},6`,5,{taper:0});
 g.restore();
 // near arm with the poker
 g.save();g.translate(-62,-228);const hx=-26-P.s*10,hy=84+P.s*4;
 g.save();g.translate(hx,hy);g.rotate(1.1+P.s*.1);mdTube(g,[[0,44],[0,-150]],13,HO.soot,{ink:5.5});hoMelt(g,[[-7,-148,1],[7,-148,1],[9,-196],[22,-214,1],[30,-198],[34,-226],[2,-244,1],[-8,-200]],{lw:5});S(g,mdOval(0,56,17,16),...MD.brass,{lw:5});S(g,mdOval(0,56,7,6),INK,null,{lw:0});g.restore();
 const k=joint([0,0],[hx,hy],52,1);mdTube(g,[[0,0],k,[hx,hy]],25,c,{ink:5.5});mdPiece(g,mdOval(hx,hy,20,19),HO.soot,{lw:5});
 mdPiece(g,[[-40,18],[-38,-22],[0,-40],[40,-20],[42,20],[0,28]],HO.iron,{lw:6.5,sh:[-9,-10]});for(const x of[-20,2,24])mdPiece(g,[[x-8,-26,1],[x-4,-50,1],[x+9,-28,1]],MD.steel,{lw:4.5,sh:[-3,-3]});g.restore();
 g.restore()}});
