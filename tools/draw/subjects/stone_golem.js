// Schuttbot: a mine cart full of rubble that stood up
creature('stone_golem',{w:520,h:400,foot:[255,345],upm:148,frames:8,seed:521,shadow:[1.5,.75],draw:(g,i)=>{const P=botWalk(i,8,{k:.8}),t=turn(i),a=Math.sin(t);
 const foot=(x,l)=>grp(g,x,-60,l[0]*1.3,l[1],l[2]*.6,()=>{S(g,`M${x-17},-96 L${x+17},-96 L${x+15},-26 L${x-15},-24 Z`,...MINE.steel,{lw:4.6,sh:[-7,-4]});line(g,`M${x-16},-66 L${x+15},-62`,2.6);line(g,`M${x-15},-48 L${x+15},-45`,2.6);S(g,`M${x-34},6 C${x-40},-16 ${x-24},-34 ${x+2},-34 C${x+30},-34 ${x+46},-18 ${x+44},6 Z`,...MINE.rock,{lw:5,sh:[-8,-8]})});
 foot(-44,P.l1);foot(40,P.l2);
 g.save();g.translate(P.bx,P.by);g.translate(0,-80);g.rotate(P.rot*.8);g.translate(0,80);
 const fist=(x,y,s,k)=>{pipe(g,`M${x*.8},-176 Q${x*1.16},-170 ${x},${y-30}`,15,...MINE.steel);for(const q of[.35,.6,.85])line(g,`M${x*.95+x*.1*q-9},${-176+(y+146)*q} l18,5`,2.4);rock(g,x,y,40,k,'#b7aec6','#7a719c')};
 fist(-122,-92+a*16,1,1);
 rock(g,-54,-208,34,0);rock(g,52,-214,36,1,'#b5a3b0','#77628a');rock(g,-4,-236,42,2);rock(g,-28,-202,26,1,'#c0b6cc','#8379a5');rock(g,22,-202,26,0);shard(g,64,-226,42,10,.5);
 S(g,'M-96,-196 C-60,-188 50,-190 104,-202 L78,-84 C50,-72 -40,-70 -68,-80 Z',...MINE.rust,{lw:6.5,sh:[-22,-12],in(h){S(h,'M-120,-198 L120,-206 L116,-182 L-120,-176 Z',...MINE.steel,{lw:4,sh:[-6,-5]});S(h,'M-100,-98 L110,-104 L100,-84 L-90,-76 Z',...MINE.steel,{lw:3.6,sh:[-6,-5]});line(h,'M-58,-176 L-46,-96',3);line(h,'M88,-180 L74,-102',3);for(const[x,y]of[[-70,-150],[-60,-128]])line(h,`M${x},${y} l3,22`,6,{c:'#e09a5c'})}});
 rivets(g,[[-82,-184],[-46,-182],[0,-184],[48,-188],[88,-192],[-48,-88],[60,-92]]);
 // the broken front flap is the mouth, stones are the teeth
 S(g,'M-36,-124 L64,-130 L54,-94 L-26,-92 Z',MINE.dark,null,{lw:4.6});for(const[x,y,r,k]of[[-10,-100,15,0],[20,-102,17,1],[48,-106,13,2]])rock(g,x,y,r,k,"#e6dde0","#a99db8");
 lampEye(g,34,-154,26,{lid:4});lampEye(g,-24,-152,15,{lid:5});
 S(g,'M-100,-88 C-102,-112 -66,-118 -58,-94 C-54,-70 -94,-62 -100,-88 Z',...MINE.steel,{lw:4.6,sh:[-6,-6]});S(g,'M-86,-90 C-86,-100 -72,-102 -70,-92 C-70,-80 -86,-80 -86,-90 Z',MINE.dark,null,{lw:2.6});
 fist(122,-88-a*16,1,2);
 g.restore()}});
