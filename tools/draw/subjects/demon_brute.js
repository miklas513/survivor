// Kesselschläger: a boiler with fists like sledgehammers.
creature('demon_brute',{w:620,h:480,foot:[300,425],upm:155,seed:931,lw:1.5,shadow:[1.55,.75],draw:(g,i)=>{const P=mdStep(i,8,80,20,22),c=MD.rust,y=P.bob*1.4;
 const arm=(sx,sy,hx,hy,far)=>{const k=joint([sx,sy],[hx,hy],52,far?-1:1),m=far?['#7d83a6','#4a5080']:MD.steel;mdTube(g,[[sx,sy],[k[0],k[1]]],far?22:26,m,{ink:5.5});mdTube(g,[[k[0],k[1]],[hx,hy-20]],far?15:18,far?['#a67a58','#6a4560']:MD.brass,{ink:5.5});mdPiece(g,mdOval(k[0],k[1],far?17:20,far?16:19),far?HO.iron:HO.iron,{lw:5});
  g.save();g.translate(hx,hy);g.rotate((hx<0?-1:1)*-.12+P.s*.12);mdPiece(g,[[-52,-36,1],[-27,-38,1],[-20,-24,1],[20,-26,1],[27,-40,1],[52,-38,1],[56,34,1],[30,38,1],[20,25,1],[-18,27,1],[-26,38,1],[-52,36,1]],far?["#7d83a6","#4a5080"]:MD.steel,{lw:6.5,sh:[-9,-13],in(h){line(h,"M-40,-40 L-41,40",4,{taper:0});line(h,"M41,-42 L43,40",4,{taper:0})}});mdBolt(g,0,0,5);g.restore()};
 mdLeg(g,[20,-70+y],[P.far[0]*.8+8,P.far[1]-10,P.far[2]*.4],{l:38,c:['#4b507c','#2f3261'],w:[20,18,17],knob:15,shoe:mdShoe(62,30,MD.dark)});
 arm(56,-184+y,118+P.s*18,-96+y-P.s*16,true);
 mdLeg(g,[-28,-70+y],[P.near[0]*.8-6,P.near[1],P.near[2]*.4],{l:38,c:HO.iron,w:[22,20,19],knob:17,shoe:mdShoe(68,34,MD.dark)});
 g.save();g.translate(0,y);g.rotate(.03+P.s*.05);
 // steam pipe on the back
 mdTube(g,[[-52,-180],[-82,-210],[-80,-262]],24,MD.brass,{ink:6});mdPiece(g,[[-100,-276,1],[-60,-278,1],[-62,-256,1],[-98,-254,1]],MD.steel,{lw:5});for(const k of[0,1]){const q=(P.t+k*.5)%1;hoPuff(g,-84-q*34,-292-q*26,17,q)}
 // boiler
 mdPiece(g,[[-70,-62],[-94,-130],[-86,-212],[-46,-250],[34,-252],[78,-214],[88,-132],[64,-60],[0,-46]],c,{lw:7,sh:[-24,-14],in(h){for(const y of[-208,-82])S(h,`M-120,${y} Q0,${y+20} 120,${y} L120,${y+18} Q0,${y+38} -120,${y+18} Z`,MD.steel[0],MD.steel[1],{lw:4.5,sh:[-10,-5]});for(const x of[-70,-40,-6,30,62])for(const y of[-199,-73])mdBolt(h,x,y+14-Math.abs(x)*.12,3);dry(h,-54,-150,70,-1.5,18,'#e29a72',.6)}});
 // fire door: the mouth
 mdPiece(g,[[-22,-116,1],[62,-122,1],[58,-78],[44,-66],[-6,-64],[-20,-76]],HO.iron,{lw:6});mdPiece(g,[[-10,-106,1],[50,-110,1],[46,-82],[36,-76],[-2,-75],[-9,-82]],[HO.hot,'#d98a2b'],{lw:4.5});for(const x of[4,20,36])line(g,`M${x},-112 L${x},-74`,6.5,{taper:0});
 // face: two gauges, one broken
 mdLens(g,42,-154,18,MD.brass,{lid:1.2,lid2:.5,lw:9});S(g,mdOval(-8,-152,21,20),...MD.brass,{lw:5});S(g,mdOval(-7,-152,14,13),...MD.cream,{lw:3.4,sh:[-3,-3]});line(g,`M-7,-152 l${Math.cos(P.a)*6},${-9}`,3.6,{c:'#b8404a',taper:0});line(g,'M-16,-160 L0,-146',2.6);line(g,'M-34,-172 L14,-164',9,{taper:0});
 // funnel hat
 mdPiece(g,[[-40,-244,1],[-16,-276,1],[14,-278,1],[44,-246,1],[0,-236]],MD.steel,{lw:5.5});mdBolt(g,0,-284,6,'#e0785a');
 mdPiece(g,[[-72,-170,1],[-44,-176,1],[-42,-142,1],[-70,-138,1]],MD.brass,{lw:4,sh:[-4,-4]});mdBolt(g,-62,-162,2.5,INK);mdBolt(g,-52,-148,2.5,INK);
 g.restore();arm(-70,-184+y,-92-P.s*24,-88+y+P.s*18,false)}});
