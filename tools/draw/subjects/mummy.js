// Kabelmumie: robot wrapped in old cables, arms stretched out, loose plugs swing behind.
creature('mummy',{w:480,h:420,foot:[215,365],upm:158,seed:821,lw:1.5,shadow:[1.15,.6],draw:(g,i)=>{const P=mdStep(i,8,84,20,12),c=['#e3d3ad','#a08b9c'],sw=P.s*6;
 mdLeg(g,[-10,-84+P.bob],[P.far[0]+6,P.far[1]-8,P.far[2]*.5],{l:46,c:['#a394a8','#6a5f86'],w:[17,15,13],knob:13,shoe:mdShoe(52,26,MD.dark)});
 // far arm
 mdTube(g,[[26,-178+P.bob],[70,-168+P.bob],[116,-182+P.bob+sw]],22,['#a394a8','#6a5f86'],{rings:11});mdPiece(g,mdOval(128,-184+P.bob+sw,15,14),MD.dark,{lw:4});
 const near=[P.near[0]-8,P.near[1],P.near[2]*.5];
 mdLeg(g,[-26,-84+P.bob],near,{l:46,c,w:[18,16,14],knob:14,shoe:mdShoe(56,28,MD.dark)});
 g.save();g.translate(0,P.bob);g.rotate(.06+P.s*.05);
 // plugs hanging behind
 for(const[k,x,y,l]of[[0,-52,-190,74],[1,-60,-130,60]]){const q=Math.sin(P.a+k)*12;const e=[x-46-q,y+l];mdTube(g,[[x+10,y],[x-26,y+10],[x-34-q*.5,y+l*.5],e],9,k?MD.red:MD.blue,{ink:4.5});grp(g,0,0,e[0],e[1],.3,()=>{mdPiece(g,[[-10,-4,1],[10,-4,1],[8,18,1],[-8,18,1]],MD.dark,{lw:4,sh:[-3,-3]});line(g,'M-4,19 L-4,30',4,{c:'#dfe4ee',taper:0});line(g,'M5,19 L5,30',4,{c:'#dfe4ee',taper:0})})}
 // body: a fat spindle of cables
 mdPiece(g,[[-58,-82],[-66,-130],[-54,-188],[-30,-206],[28,-206],[52,-186],[58,-132],[46,-80],[0,-70]],c,{lw:6.5,sh:[-18,-10],in(h){let k=0;for(let y=-210;y<-60;y+=17){const a=(k++%2?1:-1)*9,col=[null,'#c98f6a',null,'#7f97b8',null,null,'#b9746a',null,null][k%9];if(col)line(h,`M-80,${y+9+a} Q0,${y+26} 80,${y+9-a}`,11,{c:col,taper:0,heavy:0});line(h,`M-80,${y+a} Q0,${y+17} 80,${y-a}`,3.4,{taper:0})}}});
 // head, half hidden
 g.save();g.translate(10,-204);g.rotate(-.04-P.s*.04);
 mdPiece(g,[[-48,8],[-54,-36],[-36,-74],[6,-86],[44,-70],[56,-32],[46,8],[0,16]],c,{lw:6,sh:[-14,-12],in(h){S(h,mdPath([[-20,-54],[70,-56],[70,-16],[-20,-14]]),'#2b2350',null,{lw:4});line(h,'M-60,-62 Q0,-46 64,-74',3.4,{taper:0});line(h,'M-60,-76 Q0,-60 60,-84',3.4,{taper:0});line(h,'M-60,-2 Q0,14 64,-8',3.4,{taper:0});line(h,'M-64,-40 Q-40,-30 -18,-34',3.4,{taper:0})}});
 mdEye(g,24,-36,13);line(g,'M-4,-58 L54,-44',7,{taper:0,c:'#e3d3ad'});line(g,'M-4,-63 L56,-50',3);
 // bent aerial, the last thing that was not wrapped
 mdTube(g,[[-14,-82],[-20,-104],[-4,-118+sw*.6]],5,MD.steel,{ink:4});mdBolt(g,-2,-120+sw*.6,6,'#e0785a');
 g.restore();
 // near arm with a hanging end
 mdTube(g,[[-20,-172],[34,-156],[104,-158-sw]],25,c,{rings:11});mdTube(g,[[78,-148-sw],[80,-120-sw],[92-sw,-104]],7,c,{ink:4});
 mdPiece(g,mdOval(116,-160-sw,18,17),MD.dark,{lw:4.6});for(const a of[-.5,0,.5])mdTube(g,[[126,-160-sw+a*20],[146,-164-sw+a*30],[150,-150-sw+a*30]],7,MD.steel,{ink:4});
 g.restore()}});
