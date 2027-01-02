// Funkling: a welding torch that ran away. Bent neck, flame in front, a cut hose as tail.
creature('fire_imp',{w:460,h:440,foot:[200,385],upm:178,seed:911,lw:1.6,shadow:[.95,.45],draw:(g,i)=>{const P=mdStep(i,8,96,46,8),y=P.bob*2.2,c=HO.gas;
 mdLeg(g,[10,-64+y],[P.far[0]+6,P.far[1]-6,P.far[2]],{l:36,c:['#4b5585','#2f3566'],w:[10,9,7],knob:9,shoe:mdShoe(44,22,['#8a5346','#5b3350'])});
 mdTube(g,[[26,-130+y],[54,-122+y+P.s*14],[72,-146+y+P.s*22]],10,MD.steel,{ink:5});mdPiece(g,mdOval(75,-152+y+P.s*22,10,10),MD.rust,{lw:4});
 g.save();g.translate(0,y);g.rotate(.13+P.s*.07);
 // hose tail, cut off
 mdTube(g,[[-28,-70],[-62,-58],[-84,-84-P.s*12],[-116,-82-P.s*20]],12,MD.red,{ink:5,rings:10});mdPiece(g,[[-112,-92-P.s*20,1],[-128,-90-P.s*20,1],[-126,-72-P.s*20,1],[-112,-73-P.s*20,1]],MD.brass,{lw:4,sh:[-2,-3]});
 // bottle body
 mdPiece(g,[[-36,-58],[-42,-120],[-34,-160],[-12,-178],[14,-178],[36,-158],[42,-118],[34,-56],[0,-46]],c,{lw:6,sh:[-14,-10],in(h){S(h,'M-60,-92 Q0,-78 60,-94 L60,-78 Q0,-62 -60,-76 Z','#e6dab6','#a99aae',{lw:3.4});line(h,'M-24,-152 Q-32,-120 -26,-100',6,{c:'#a9dcc0'})}});
 mdLens(g,15,-128,17,MD.brass,{lid:1.2,lid2:.35,lw:8});line(g,'M0,-98 Q18,-90 34,-100',4.5,{taper:0});mdPiece(g,[[8,-95,1],[18,-94,1],[13,-84,1]],MD.cream,{lw:2.6,sh:[0,0]});
 // valve wheel and bent neck
 mdPiece(g,[[-18,-194,1],[18,-194,1],[20,-172,1],[-20,-172,1]],MD.brass,{lw:5});
 mdTube(g,[[0,-190],[-4,-226],[20,-250],[52,-244]],17,MD.brass,{ink:5.5});
 g.save();g.translate(-24,-206);g.rotate(P.t*TAU*.25);for(let k=0;k<4;k++){g.rotate(TAU/4);mdPiece(g,mdOval(0,-13,7,8),MD.red,{lw:3.6,sh:[-2,-2]})}mdBolt(g,0,0,5);g.restore();
 mdPiece(g,[[44,-262,1],[76,-254,1],[72,-228,1],[40,-230,1]],MD.steel,{lw:5,sh:[-4,-7]});
 g.save();g.translate(74,-242);g.rotate(1.15-P.s*.12);mdFlame(g,0,2,44,88+(i%2)*12,i);g.restore();
 // near arm
 mdTube(g,[[-28,-122],[-50,-100-P.s*12],[-34,-78-P.s*20]],11,MD.steel,{ink:5});mdPiece(g,mdOval(-30,-74-P.s*20,11,11),MD.rust,{lw:4});
 g.restore();
 mdLeg(g,[-12,-64+y],[P.near[0]-4,P.near[1],P.near[2]],{l:36,c:['#6b76a6','#454c7e'],w:[11,10,8],knob:10,shoe:mdShoe(48,24,['#a8624d','#6b3a55'])})}});
