// Tresorwächter: elite, hides behind the door of a safe and carries a giant key.
creature('tomb_guard',{w:620,h:560,foot:[290,500],upm:160,seed:851,lw:1.5,shadow:[1.7,.8],draw:(g,i)=>{const P=mdStep(i,8,92,22,24),c=['#8a8fb0','#525a86'],d=MD.dark,y=P.bob;
 mdLeg(g,[16,-112+y],[P.far[0]+8,P.far[1]-10,P.far[2]*.5],{l:60,c:['#6c7198','#434a75'],w:[21,18,16],knob:17,shoe:mdShoe(66,32,d)});
 // arm with the key, behind
 g.save();g.translate(-44,-226+y);g.rotate(-.18+P.s*.08);mdTube(g,[[6,0],[-44,26],[-64,-6]],26,c,{rings:14});
 g.save();g.translate(-68,-16);g.rotate(-.14);mdTube(g,[[0,70],[0,-118]],15,MD.brass,{ink:6});mdPiece(g,[[4,-112,1],[46,-114,1],[46,-96,1],[28,-94,1],[28,-82,1],[46,-82,1],[46,-64,1],[4,-62,1]],MD.brass,{lw:5});S(g,mdOval(0,92,31,28),...MD.brass,{lw:6});S(g,mdOval(0,92,13,12),'#e9d3a6',null,{lw:4.4});g.restore();
 mdPiece(g,mdOval(-68,-10,21,19),d,{lw:5});g.restore();
 mdLeg(g,[-34,-112+y],[P.near[0]-6,P.near[1],P.near[2]*.5],{l:60,c,w:[23,20,18],knob:19,shoe:mdShoe(74,36,d)});
 g.save();g.translate(0,y);g.rotate(.03+P.s*.035);
 // body: a strongbox
 mdPiece(g,[[-78,-112],[-88,-250,1],[-60,-272],[58,-274],[78,-250,1],[70,-108],[0,-96]],c,{lw:7,sh:[-22,-12],in(h){S(h,'M-110,-150 L110,-150 L110,-128 L-110,-128 Z',d[0],d[1],{lw:4});for(const x of[-66,-36,-6])mdBolt(h,x,-139,3.6);line(h,'M-64,-240 L-64,-170',4);}});
 for(const k of[0,1,2])line(g,`M${-54+k*13},-206 l-4,34`,5,{c:INK});
 // head: small, with a slot for letters and a striped cloth
 g.save();g.translate(12,-272);g.rotate(-P.s*.05);
 mdPiece(g,[[-56,20],[-62,-36],[-44,-82],[0,-96],[46,-80],[58,-36],[40,-30],[-20,-34],[-30,26]],MD.blue,{lw:6,sh:[-10,-12],in(h){for(const x of[-54,-28,0,28])line(h,`M${x-6},20 Q${x-4},-50 ${x+18},-104`,9,{c:'#e8d9b4',taper:0,heavy:0})}});
 mdPiece(g,[[-30,6],[-32,-46],[6,-58],[46,-46],[48,4],[10,16]],MD.steel,{lw:5.5,sh:[-8,-9]});S(g,'M-16,-38 L46,-40 L46,-18 L-14,-16 Z','#2b2350',null,{lw:3.6});mdEye(g,8,-28,7.5);mdEye(g,32,-29,7.5);line(g,'M-8,-4 L40,-6',4,{taper:0});for(const x of[2,14,26])line(g,`M${x},-10 L${x},1`,3);
 g.restore();
 // the door
 g.save();g.translate(62,-150+P.s*5);g.rotate(.04-P.s*.03);
 mdPiece(g,[[-62,-98,1],[56,-108,1],[74,-96,1],[78,104,1],[62,116,1],[-60,108,1]],['#6f8f9d','#3f5a7d'],{lw:8,sh:[-18,-16],in(h){S(h,'M-46,-82 L50,-90 L60,-80 L62,88 L50,98 L-46,92 Z','#86a9ae','#527291',{lw:4.5,sh:[-10,-12]})}});
 for(const[x,z]of[[-54,-90],[62,-98],[68,104],[-52,100]])mdBolt(g,x,z,4.4);
 // hinges and wheel
 for(const z of[-60,60])mdPiece(g,[[-78,z-14,1],[-50,z-15,1],[-50,z+13,1],[-78,z+14,1]],MD.brass,{lw:5});
 g.save();g.translate(10,2);g.rotate(P.t*TAU*.25);for(let k=0;k<4;k++){g.save();g.rotate(k*TAU/4+.2);mdTube(g,[[0,0],[0,-50]],10,MD.brass,{ink:5});mdPiece(g,mdOval(0,-54,10,10),MD.red,{lw:4,sh:[-3,-3]});g.restore()}S(g,mdOval(0,0,22,21),...MD.brass,{lw:5.5});mdBolt(g,0,0,5);g.restore();
 // dent and scratches of many burglars
 for(const k of[0,1,2,3])line(g,`M${26+k*8},76 l3,-18`,3,{c:'#e6ecec'});line(g,'M22,64 l38,6',3,{c:'#e6ecec'});line(g,'M-34,-70 L-6,-44',3.4);line(g,'M-30,-52 L-14,-66',3);
 g.restore();g.restore()}});
