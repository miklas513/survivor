// Shared parts of the forest crew. All names start with fo.
const FO={iron:['#9aa1b8','#5f6688'],wood:['#a78463','#67495a'],pot:['#b56c52','#743f55'],cloth:['#e6dcc6','#a79bb4'],coal:['#565a7d','#33355a'],gold:['#d9a63a','#9a6a3c'],moss:['#7fb98f','#427c7d'],bark:['#9a7463','#5b4263']};
// draws f around its own joint at x,y, turned by a
function foAt(g,x,y,a,f,sx=1,sy=sx){g.save();g.translate(x,y);g.rotate(a);g.scale(sx,sy);f(g);g.restore()}
function foDots(g,r,...pts){g.fillStyle=INK;for(const[x,y]of pts){g.beginPath();g.ellipse(x,y,r,r*.85,.4,0,7);g.fill()}}
// bent limb from a to b; w: three widths
function foLimb(g,a,b,l,dir,w,c,o){limb(g,a,joint(a,b,l,dir),b,w,c[0],c[1],o)}
// one step of a heavy walker to the right: [x,y,turn]
function foStep(t,step=70,lift=30){t=(t%1+1)%1;if(t<.56)return[step*(.5-t/.56),0,0];const k=(t-.56)/.44;return[step*(k-.5),-Math.sin(k*Math.PI)*lift,.45*(1-k)-.25*k]}
// walking pose: feet, bounce, sway and swinging arms
function foWalk(i,n=8,o={}){const t=i/n,a=Math.sin(t*TAU);return{t,f1:foStep(t,o.step,o.lift),f2:foStep(t+.5,o.step,o.lift),bx:a*(o.side??3),by:-Math.abs(Math.sin(t*TAU+.9))*(o.hop??8),rot:Math.sin(t*TAU+.4)*(o.sway??.05),swing:Math.cos(t*TAU),wave:a}}
// glowing eye, round or cut by a lid
function foEye(g,x,y,r,c='#ff5a2e',core='#ffe2b0'){glow(g,c,r*.9,()=>{trace(g,wob(sample(`M${x-r},${y} C${x-r},${y-r*1.3} ${x+r},${y-r*1.3} ${x+r},${y} C${x+r},${y+r*1.25} ${x-r},${y+r*1.25} ${x-r},${y} Z`),1));g.fillStyle=c;g.fill();g.fill()});g.fillStyle=core;g.beginPath();g.ellipse(x-r*.25,y-r*.25,r*.42,r*.36,-.4,0,7);g.fill()}
function foSmoke(g,x,y,r,c='#e9e2ee',s='#b5aecb'){S(g,`M${x-r},${y} C${x-r*1.3},${y-r} ${x-r*.3},${y-r*1.5} ${x},${y-r*.9} C${x+r*.6},${y-r*1.5} ${x+r*1.5},${y-r*.5} ${x+r},${y+r*.1} C${x+r*1.2},${y+r*.9} ${x+r*.1},${y+r*1.1} ${x-r*.1},${y+r*.6} C${x-r*.8},${y+r*1.1} ${x-r*1.3},${y+r*.5} ${x-r},${y} Z`,c,s,{lw:4,sh:[-4,-5]})}
// pole with two outlines, as in the sample robots
function foPole(g,x1,y1,x2,y2,w,c){S(g,`M${x1-w},${y1} L${x2-w*.8},${y2} L${x2+w*.8},${y2} L${x1+w},${y1} Z`,c[0],c[1],{lw:4.2,sh:[-w*.5,-2],ang:-1.5})}
// heavy boot, heel at 0,0 below the ankle, tip to the right
function foBoot(g,f,s,c){foAt(g,f[0],f[1],f[2],h=>{S(h,'M-26,-44 C-10,-38 10,-38 24,-44 C26,-30 48,-26 58,-12 C62,0 56,6 44,6 L-28,7 C-36,-8 -34,-28 -26,-44 Z',c[0],c[1],{lw:5,sh:[-6,-8]});line(h,'M-29,-5 C0,-1 30,-2 56,-7',2.6)},s)}
function foLeaf(g,x,y,a,s,c='#7fb98f',d='#427c7d'){foAt(g,x,y,a,h=>{S(h,'M0,2 C-16,-8 -16,-28 0,-44 C16,-28 16,-8 0,2 Z',c,d,{lw:3.6,sh:[-4,-3]})},s)}

// Flattersegel: torn sail with a pulley as head, flaps like a bat. u: -1 wings down .. 1 wings up
function foSailBat(g,u,bob){g.save();g.translate(0,-205+bob);
 const wing=()=>{const W=[72,-46-44*u],T=[176,-22-92*u],p1=[142,44-62*u],p2=[92,58-36*u],p3=[38,52-10*u];
  S(g,`M10,-22 Q40,${-46-20*u} ${W} Q128,${-58-76*u} ${T} Q150,${8-76*u} ${p1} L${p1[0]-12},${p1[1]-12} L${p1[0]-18},${p1[1]+2} Q110,${24-44*u} ${p2} Q62,${30-20*u} ${p3} Q22,30 6,26 Z`,'#8f6fa8','#54407e',{lw:6,sh:[-8,-16],in(h){S(h,`M${W[0]-16},${W[1]+34} l34,-8 l8,30 l-34,9 Z`,'#e6dcc6','#a79bb4',{lw:3.4,sh:[-4,-4]})}});
  for(const p of[p1,p2])line(g,`M${W} Q${(W[0]+p[0])/2+10},${(W[1]+p[1])/2} ${p}`,3.4);
  line(g,`M8,-20 Q40,${-44-20*u} ${W} Q128,${-56-76*u} ${T}`,11,{taper:0,heavy:0});line(g,`M8,-20 Q40,${-44-20*u} ${W} Q128,${-56-76*u} ${T}`,5,{taper:0,heavy:0,c:'#c9a27c'});
  for(const k of[0,8])line(g,`M${W[0]-7+k},${W[1]-9} L${W[0]-5+k},${W[1]+9}`,3.2,{c:'#efe3c4'})};
 g.save();g.scale(-1,1);wing();g.restore();wing();
 line(g,`M-4,40 C-12,62 10,74 ${-4-u*8},98`,6,{taper:0,heavy:0});line(g,`M-4,40 C-12,62 10,74 ${-4-u*8},98`,2.6,{taper:0,heavy:0,c:'#e6dcc6'});S(g,`M${-12-u*8},92 l16,2 l4,22 l-9,-5 l-6,8 l-7,-9 l-6,3 Z`,'#e6dcc6','#a79bb4',{lw:3.6});
 S(g,'M-34,-30 L-26,-58 L-10,-40 L12,-41 L28,-60 L35,-28 C42,0 32,34 2,44 C-28,38 -42,4 -34,-30 Z','#b58a62','#70495a',{lw:6,sh:[-10,-10]});
 S(g,'M-26,-20 C-10,-30 12,-30 27,-19 L26,10 C10,18 -12,18 -26,8 Z','#3a2344',null,{lw:3.6});foEye(g,-12,-6,8);foEye(g,13,-7,10);
 S(g,'M-9,15 L-4,30 L1,17 Z','#efe3c4',null,{lw:2.8});S(g,'M5,17 L11,29 L15,13 Z','#efe3c4',null,{lw:2.8});
 g.restore()}

// Bootsmaat: sailor shirt on an oil drum, bucket as helmet, mop as halberd
function foMate(g,P){const I=FO.iron;
 foLimb(g,[-26,-98],[P.f2[0]-32,P.f2[1]-36],44,-1,[17,15,13],['#4b4a78','#2e2d55']);foBoot(g,[P.f2[0]-32,P.f2[1],P.f2[2]],.95,['#7d8098','#4c5074']);
 g.save();g.translate(P.bx,P.by);g.translate(0,-95);g.rotate(P.rot);g.translate(0,95);
 const q=[-112+P.swing*14,-120-P.swing*5];foLimb(g,[-70,-206],q,56,1,[17,16,14],I);S(g,`M${q[0]-20},${q[1]-16} c12,-12 34,-10 40,6 c4,18 -6,32 -24,32 c-18,0 -26,-20 -16,-38 Z`,'#b56c52','#743f55',{lw:5,sh:[-5,-6]});
 g.restore();
 foLimb(g,[30,-98],[P.f1[0]+30,P.f1[1]-36],44,-1,[18,16,14],['#5d5c8f','#37366a']);foBoot(g,[P.f1[0]+30,P.f1[1],P.f1[2]],1,I);
 g.save();g.translate(P.bx,P.by);g.translate(0,-95);g.rotate(P.rot);g.translate(0,95);
 S(g,'M-76,-92 C-94,-140 -90,-205 -66,-238 C-30,-250 32,-250 66,-238 C92,-204 92,-140 78,-92 C40,-76 -40,-76 -76,-92 Z','#e6dcc6','#a79bb4',{lw:6.5,sh:[-24,-10],in(h){for(const y of[-214,-176,-138])S(h,`M-110,${y} C-50,${y+18} 50,${y+18} 110,${y-2} L110,${y+17} C50,${y+36} -50,${y+36} -110,${y+19} Z`,'#4f5fa8','#343a7c',{lw:0})}});
 S(g,'M-82,-112 C-40,-96 42,-96 84,-114 L82,-92 C40,-74 -40,-74 -80,-90 Z','#7a4f45','#4b2f43',{lw:4.4,sh:[-4,-6]});S(g,'M-16,-106 L16,-107 L18,-80 L-14,-79 Z',...FO.gold,{lw:4});
 S(g,'M-60,-242 C-20,-226 24,-226 64,-244 L58,-222 C40,-212 26,-210 16,-208 L24,-176 L4,-190 L-10,-174 L-6,-210 C-30,-212 -48,-220 -60,-242 Z','#c9605c','#853c5c',{lw:4.6,sh:[-4,-6]});
 // bucket, upside down
 foAt(g,2,-236,P.head||0,h=>{line(h,'M-60,-10 C-54,34 52,36 66,-12',6,{taper:0,heavy:0});line(h,'M-60,-10 C-54,34 52,36 66,-12',2.4,{taper:0,heavy:0,c:I[0]});
  S(h,'M-70,6 L-50,-96 C-20,-106 26,-106 52,-95 L74,4 C34,20 -32,20 -70,6 Z',...I,{lw:6.5,sh:[-18,-8],in(k){S(k,'M-90,-14 C-40,4 44,4 90,-16 L90,-4 C44,16 -40,16 -90,-2 Z','#c9cede','#8088ab',{lw:3})}});
  S(h,'M-36,-56 C-6,-46 30,-48 64,-60 L66,-32 C34,-20 -4,-20 -34,-28 Z','#2b2147',null,{lw:4});foEye(h,6,-37,9);foEye(h,42,-41,11);
  line(h,'M-44,-78 L-28,-70 L-34,-60',3);foDots(h,3,[-52,-4],[-20,2],[20,3],[56,-4]);line(h,'M24,-90 C30,-84 32,-78 28,-70',2.6)});
 // mop
 foAt(g,98,-150,.1+P.swing*.05,h=>{foPole(h,0,142,0,-190,6.5,FO.wood);
  S(h,'M-10,-176 L10,-178 C44,-196 52,-226 40,-254 C26,-236 12,-226 -6,-224 Z','#c9cede','#8088ab',{lw:5,sh:[-6,-6]});
  const w=P.wave*7;S(h,`M-16,-208 C-44,-204 -60,${-178+w} ${-64+w},-140 L-48,-154 L${-46+w},-122 L-32,-148 L${-24+w},-118 L-14,-150 L${2+w},-130 L8,-182 C14,-206 0,-216 -16,-208 Z`,'#e6dcc6','#a79bb4',{lw:5.2,sh:[-7,-8]});line(h,`M-22,-194 C-36,-182 -42,-166 -44,-154`,2.6);line(h,'M-10,-192 C-18,-178 -22,-164 -24,-150',2.6);
  S(h,'M-15,-198 L15,-202 L15,-180 L-14,-176 Z','#b56c52','#743f55',{lw:4})});
 foLimb(g,[66,-208],[98,-150],40,1,[18,17,14],I);S(g,'M82,-162 C90,-174 112,-172 118,-156 C120,-140 108,-130 94,-134 C82,-138 76,-150 82,-162 Z','#b56c52','#743f55',{lw:5,sh:[-5,-6]});
 S(g,'M46,-236 C62,-250 92,-240 96,-212 C90,-198 62,-196 50,-204 Z','#c9605c','#853c5c',{lw:5,sh:[-6,-7]});line(g,'M66,-240 C62,-226 62,-214 66,-202',6,{c:'#efe3c4',taper:0});
 g.restore()}

// Der Smutje: a stove that walks. P.cook: height of the cleaver
function foCook(g,P){const C=FO.coal,I=FO.iron;
 const leg=(x,f)=>{foAt(g,f[0]+x,f[1],f[2],h=>S(h,'M-34,-18 C-22,-34 20,-36 34,-20 L48,-4 L38,6 L26,-2 L16,8 L4,-1 L-8,8 L-18,0 L-38,6 Z',...I,{lw:5.5,sh:[-5,-7]}));foLimb(g,[x,-92],[f[0]+x-2,f[1]-24],46,-1,[24,20,16],C)};
 leg(-58,P.f2);
 g.save();g.translate(P.bx,P.by);g.translate(0,-90);g.rotate(P.rot);g.translate(0,90);
 // chimney and smoke
 const sm=(P.t||0);S(g,'M-102,-250 L-104,-350 C-96,-358 -70,-358 -62,-350 L-60,-250 Z',...C,{lw:5.5,sh:[-10,-4]});S(g,'M-112,-352 C-98,-366 -66,-366 -54,-352 L-56,-336 C-72,-328 -96,-328 -110,-336 Z',...I,{lw:5});
 for(const k of[0,.5]){const u=(sm+k)%1;foSmoke(g,-84-u*46,-376-u*56,10+13*u)}
 // back arm with pan
 const q=[-132+P.swing*12,-150-P.swing*8];foLimb(g,[-92,-226],q,58,1,[18,17,15],I);
 foAt(g,...q,.5+P.swing*.12,h=>{foPole(h,0,-14,0,46,7,FO.wood);S(h,'M-40,78 C-42,44 40,42 42,78 C42,112 -38,114 -40,78 Z',...C,{lw:5.5,sh:[-8,-6]});S(h,'M-26,79 C-26,58 26,57 28,79 C26,98 -24,100 -26,79 Z','#3a3a5c',null,{lw:3})});S(g,`M${q[0]-20},${q[1]-16} c12,-12 36,-10 40,6 c4,18 -6,32 -24,32 c-18,0 -26,-20 -16,-38 Z`,'#b56c52','#743f55',{lw:5,sh:[-5,-6]});
 g.restore();leg(62,P.f1);
 g.save();g.translate(P.bx,P.by);g.translate(0,-90);g.rotate(P.rot);g.translate(0,90);
 // iron box
 S(g,'M-106,-84 C-114,-150 -112,-220 -104,-274 L108,-280 C116,-220 114,-146 108,-82 C40,-72 -50,-72 -106,-84 Z',...C,{lw:7,sh:[-26,-12],in(h){S(h,'M-130,-104 L130,-106 L130,-70 L-130,-70 Z',...I,{lw:4,sh:[-4,-6]})}});
 S(g,'M-118,-276 C-60,-290 60,-294 122,-282 L120,-262 C60,-256 -60,-254 -117,-258 Z',...I,{lw:5.5,sh:[-4,-7]});foDots(g,3.4,[-96,-90],[-60,-88],[70,-88],[98,-90],[-100,-240],[102,-242]);
 // two hot plates look at you
 S(g,'M-50,-218 C-52,-252 4,-254 6,-220 C6,-190 -48,-188 -50,-218 Z',...I,{lw:5,sh:[-5,-5]});S(g,'M26,-222 C24,-262 92,-264 94,-224 C94,-190 28,-188 26,-222 Z',...I,{lw:5,sh:[-5,-5]});
 S(g,'M-40,-219 C-42,-242 -4,-243 -4,-220 C-4,-198 -38,-197 -40,-219 Z','#3a2344',null,{lw:3});S(g,'M37,-223 C36,-251 82,-252 83,-224 C83,-200 38,-198 37,-223 Z','#3a2344',null,{lw:3});foEye(g,-18,-218,11);foEye(g,64,-222,14);
 line(g,'M-58,-246 C-40,-252 -10,-248 8,-232',9);line(g,'M24,-236 C44,-256 74,-264 100,-252',9);
 // oven door as mouth
 S(g,'M-66,-162 C-20,-172 50,-174 88,-166 L86,-102 C40,-94 -20,-94 -62,-102 Z',...I,{lw:5.5,sh:[-6,-8]});
 S(g,'M-50,-148 C-10,-138 40,-140 74,-152 L72,-116 C36,-106 -12,-106 -48,-114 Z','#3a2344',null,{lw:4,in(h){glow(h,'#ffb347',20,()=>{h.fillStyle='#f0913c';h.beginPath();h.ellipse(12,-106,56,17,0,0,7);h.fill();h.fill()})}});
 for(const x of[-32,-10,12,34,56])line(g,`M${x},-146 L${x-1},-110`,7,{taper:0,heavy:0});for(const x of[-32,-10,12,34,56])line(g,`M${x},-146 L${x-1},-110`,2.8,{taper:0,heavy:0,c:I[0]});
 // moustache of two pokers
 line(g,'M14,-176 C-16,-190 -48,-172 -74,-184 C-84,-190 -80,-202 -70,-200',10,{taper:0,heavy:0});line(g,'M14,-176 C44,-192 78,-174 104,-188 C114,-196 108,-206 99,-203',10,{taper:0,heavy:0});line(g,'M14,-176 C-16,-190 -48,-172 -74,-184 C-84,-190 -80,-202 -70,-200',4.2,{taper:0,heavy:0,c:'#d9a63a'});line(g,'M14,-176 C44,-192 78,-174 104,-188 C114,-196 108,-206 99,-203',4.2,{taper:0,heavy:0,c:'#d9a63a'});
 // chef's hat
 foAt(g,8,-286,(P.head||0)+P.wave*.05,h=>{S(h,'M-52,-34 C-100,-54 -96,-112 -48,-112 C-36,-148 24,-152 40,-118 C84,-126 104,-72 56,-42 Z','#efe7d6','#a9a0c0',{lw:6.5,sh:[-14,-16]});line(h,'M-20,-46 C-28,-66 -26,-84 -18,-96',3);line(h,'M18,-48 C22,-66 20,-84 12,-98',3);S(h,'M-54,-42 C-20,-32 24,-32 58,-46 L62,-4 C26,8 -24,8 -56,0 Z','#e6dcc6','#a79bb4',{lw:5.5,sh:[-8,-6]});line(h,'M26,-30 L44,-14',2.6);line(h,'M42,-32 L28,-12',2.6)});
 // cleaver arm
 const k=[158-P.swing*8,-172-P.cook];foAt(g,...k,.25+P.cook*.004,h=>{foPole(h,0,26,0,-34,8,FO.wood);S(h,'M-18,-30 L58,-38 C66,-70 64,-104 54,-132 L-14,-124 C-22,-92 -22,-60 -18,-30 Z','#c9cede','#8088ab',{lw:6,sh:[-9,-9]});S(h,'M34,-116 C34,-124 46,-124 46,-116 C46,-108 34,-108 34,-116 Z','#3a2344',null,{lw:2.6});line(h,'M48,-92 L60,-84 L50,-74',3.2)});
 foLimb(g,[100,-166],k,38,1,[20,18,16],I);S(g,`M${k[0]-20},${k[1]-18} c12,-12 36,-10 42,6 c4,18 -6,32 -24,34 c-18,0 -28,-22 -18,-40 Z`,'#b56c52','#743f55',{lw:5.5,sh:[-5,-6]});
 g.restore()}

// Der Waldkapitän: captain grown together with his mast, branches as crown.
// P: f1,f2 feet, bx,by,rot body, hf,ha front hand and club angle, hb back claw, head, magic 0..1
function foCaptain(g,P){const B=FO.bark,M=FO.moss,coat=['#a8465e','#5f2a55'],G=FO.gold,m=P.magic||0;
 const body=f=>{g.save();g.translate(P.bx,P.by);g.translate(0,-112);g.rotate(P.rot);g.translate(0,112);f();g.restore()};
 body(()=>{ // mast with torn sail on his back
  foAt(g,-58,-230,-.16,h=>{foPole(h,0,60,0,-262,11,B);
   S(h,'M-128,-206 L96,-214 C104,-170 96,-130 104,-88 L76,-104 L60,-66 L34,-98 L6,-58 L-24,-94 L-58,-52 L-78,-96 L-112,-78 C-104,-120 -122,-160 -128,-206 Z',...M,{lw:6,sh:[-14,-16],in(k){S(k,'M-80,-170 l38,-6 l6,36 l-38,6 Z','#e6dcc6','#a79bb4',{lw:3.4})}});
   S(h,'M-142,-216 L110,-226 L111,-208 L-141,-198 Z',...B,{lw:5,sh:[-3,-5],ang:0});for(const x of[-90,-30,40,84])line(h,`M${x},-222 L${x+3},-200`,4.4,{c:'#e6dcc6',taper:0})});
  // back arm, a root claw
  const q=P.hb;foLimb(g,[-96,-272],q,78,1,[30,24,20],B);foAt(g,q[0],q[1],P.ca||0,h=>{for(const[a,l]of[[-.75,54],[-.2,66],[.4,60],[1.25,42]])foAt(h,0,0,a+Math.PI,k=>S(k,`M-13,6 C-16,${-l*.5} -12,${-l*.8} 3,${-l} C4,${-l*.7} 14,${-l*.45} 13,6 Z`,...B,{lw:5,sh:[-4,-4]}));S(h,'M-26,-14 C-14,-28 16,-28 26,-12 C28,10 12,24 -4,22 C-22,20 -32,4 -26,-14 Z',...B,{lw:5.5,sh:[-7,-7]});if(m>.3)S(h,star4(0,0,26),"#d9b0ff","#9a5fe0",{lw:3.6})})});
 // root leg
 foAt(g,P.f2[0]-48,P.f2[1],P.f2[2]*.6,h=>S(h,'M-20,-62 C-24,-30 -44,-16 -58,2 L-36,-2 L-28,10 L-10,-4 L4,10 L14,-4 L40,6 C26,-16 22,-34 22,-62 Z',...B,{lw:6,sh:[-8,-8]}));foLimb(g,[-44,-128],[P.f2[0]-47,P.f2[1]-52],50,-1,[32,27,21],B);
 foLimb(g,[46,-128],[P.f1[0]+44,P.f1[1]-50],50,-1,[32,28,24],['#4b4a78','#2e2d55']);foBoot(g,[P.f1[0]+44,P.f1[1],P.f1[2]],1.42,['#7a4f45','#4b2f43']);foAt(g,P.f1[0]+44,P.f1[1],P.f1[2],h=>S(h,'M-44,-78 C-10,-68 14,-68 42,-80 L38,-52 C12,-42 -16,-42 -42,-52 Z',...G,{lw:5,sh:[-4,-6]}));
 body(()=>{const w=P.wave*6;
  // coat
  S(g,`M-104,-300 C-136,-220 -142,-150 ${-158-w},-72 L-118,-92 L${-100-w},-54 L-70,-88 L${-48-w},-58 L-26,-92 L4,-70 L30,-92 L${56-w},-58 L76,-90 L${110-w},-56 L124,-92 L${150-w},-76 C142,-150 130,-226 106,-300 C50,-326 -50,-326 -104,-300 Z`,...coat,{lw:7.5,sh:[-34,-14]});
  S(g,'M-30,-306 C-42,-220 -40,-150 -46,-104 L0,-90 L52,-106 C48,-160 58,-240 52,-306 Z',...B,{lw:5.5,sh:[-12,-10]});line(g,'M-12,-200 C-16,-170 -12,-140 -16,-116',3.4);line(g,'M18,-210 C24,-180 16,-150 22,-116',3.4);S(g,'M-8,-160 C-8,-176 20,-176 20,-160 C20,-144 -8,-144 -8,-160 Z','#3a2344',null,{lw:3.4});
  line(g,'M-44,-296 C-56,-220 -52,-150 -60,-94',7,{c:G[0],taper:0});line(g,'M66,-296 C72,-220 64,-150 68,-94',7,{c:G[0],taper:0});for(const y of[-250,-206,-160])for(const x of[-76,86])S(g,`M${x-9},${y} C${x-9},${y-12} ${x+9},${y-12} ${x+9},${y} C${x+9},${y+12} ${x-9},${y+12} ${x-9},${y} Z`,...G,{lw:3.4,sh:[-3,-3]});
  S(g,'M-144,-142 C-60,-118 70,-118 142,-146 L144,-120 C70,-92 -60,-92 -148,-116 Z','#7a4f45','#4b2f43',{lw:5,sh:[-5,-7]});S(g,'M-16,-136 L30,-138 L32,-98 L-14,-96 Z',...G,{lw:5,sh:[-4,-5]});
  S(g,'M-118,-92 l44,-8 l6,-34 l-46,6 Z','#7455bd','#4a3488',{lw:3.6});
  // head
  foAt(g,10,-316,P.head||0,h=>{
   // crown of branches behind the hat
   const br=(d,...lv)=>{line(h,d,19,{heavy:0,taper:0});line(h,d,10,{c:B[0],heavy:0,taper:0});for(const[x,y,a,s]of lv)foLeaf(h,x,y,a+m*.0,s*(1+m*.35),...(m>.3?["#d9b0ff","#9a5fe0"]:M))};

   br('M-50,-76 C-74,-110 -104,-118 -128,-162',[-128,-160,-.5,1],[-100,-126,-1.4,.9],[-84,-112,.3,.8]);br('M-20,-96 C-28,-130 -52,-152 -46,-190',[-46,-186,0,1.05],[-38,-148,-1.1,.8],[-32,-134,.9,.7]);br('M22,-98 C26,-134 48,-150 46,-196',[46,-190,.2,1.1],[38,-146,1.2,.85]);br('M58,-78 C88,-102 108,-112 124,-160',[124,-156,.5,1],[106,-122,1.4,.9],[92,-106,-.1,.8]);

   // face of bark
   S(h,'M-64,-62 C-72,-10 -60,40 0,46 C60,42 76,-8 68,-62 Z',...B,{lw:6.5,sh:[-16,-12]});
   S(h,'M-52,-26 C-34,-36 -8,-32 2,-20 C-4,0 -40,4 -52,-10 Z','#3a2344',null,{lw:3.6});S(h,'M18,-22 C30,-34 56,-36 68,-26 C66,-4 34,0 20,-8 Z','#3a2344',null,{lw:3.6});
   const e=m>.3?'#b070ff':'#ff5a2e',f=m>.3?'#f0dcff':'#ffe2b0';foEye(h,-22,-15,11,e,f);foEye(h,46,-17,13,e,f);line(h,'M-62,-42 C-36,-46 -12,-40 6,-22',11);line(h,'M14,-24 C32,-42 56,-46 74,-40',11);
   // beard of moss
   S(h,'M-74,-8 C-86,40 -70,84 -40,118 L-32,88 L-12,142 L6,98 L24,136 L36,90 L56,112 C80,70 88,30 74,-10 C60,14 44,8 30,6 C14,0 2,0 -12,8 C-34,14 -58,12 -74,-8 Z',...M,{lw:6.5,sh:[-14,-14],ang:-1.4});line(h,'M-44,36 C-44,60 -38,74 -34,86',3.4,{c:M[1]});line(h,'M0,44 C2,70 -4,90 -8,104',3.4,{c:M[1]});line(h,'M42,36 C46,56 42,70 38,82',3.4,{c:M[1]});
   S(h,'M-20,26 C0,18 30,18 46,24 C36,40 -6,42 -20,26 Z','#3a2344',null,{lw:3.6});
   S(h,'M2,-22 C18,-22 30,-4 30,10 C22,22 -6,20 -8,8 C-6,-4 0,-10 2,-22 Z',B[0],B[1],{lw:5,sh:[-5,-6]});
   // two-cornered hat
   S(h,'M-122,-50 C-104,-60 -84,-64 -66,-76 C-44,-122 48,-126 72,-80 C90,-66 112,-64 130,-54 C118,-30 84,-32 64,-40 C22,-58 -22,-56 -62,-38 C-84,-28 -110,-30 -122,-50 Z','#4c5074','#2e2d55',{lw:7,sh:[-10,-16]});line(h,'M-112,-46 C-84,-38 -70,-46 -56,-54 C-20,-70 26,-70 64,-56 C84,-46 104,-44 120,-50',6.5,{c:G[0],taper:0});
   foLeaf(h,4,-70,-.55,.72,...G);foLeaf(h,8,-70,.55,.72,...G);foLeaf(h,6,-68,0,.82,...G)});
  // club: a broken spar with a lantern
  const k=P.hf;foAt(g,k[0],k[1],P.ha,h=>{S(h,'M-11,60 L-13,-60 C-22,-110 -30,-150 -30,-196 L-16,-214 L-8,-198 L6,-226 L16,-202 L30,-212 C34,-160 24,-110 13,-60 L12,60 Z',...FO.wood,{lw:6.5,sh:[-9,-8]});for(const y of[-176,-104])S(h,`M${y<-150?-32:-24},${y} L${y<-150?33:25},${y-4} L${y<-150?31:22},${y+20} L${y<-150?-30:-21},${y+22} Z`,...FO.iron,{lw:5,sh:[-5,-5]});line(h,'M-4,-70 C-8,-40 -2,-10 -5,20',3);foDots(h,3.6,[-18,-164],[16,-166]);foLeaf(h,18,-120,1.2,.85,...M);foLeaf(h,20,-112,1.9,.7,...M)});
  foLimb(g,[98,-272],k,72,1,[34,30,27],coat);foAt(g,k[0],k[1],Math.atan2(k[1]+200,k[0]-98)*.3,h=>{S(h,'M-32,-26 C-10,-36 16,-34 30,-22 L26,8 C8,18 -16,18 -32,8 Z',...G,{lw:5,sh:[-5,-7]})});S(g,`M${k[0]-18},${k[1]-14} c14,-16 42,-12 44,8 c4,20 -8,34 -26,36 c-20,0 -30,-26 -18,-44 Z`,...B,{lw:5.5,sh:[-6,-7]});
  // shoulder pieces
  for(const[x,s]of[[-104,1],[104,-1]])foAt(g,x,-296,0,h=>{S(h,'M-34,6 C-40,-22 20,-34 36,-14 L30,12 L20,2 L14,20 L4,6 L-4,22 L-14,6 L-22,20 Z',...G,{lw:5,sh:[-5,-6]})},s,1)})}
const FO_STAND={f1:[0,0,0],f2:[0,0,0],bx:0,by:0,rot:0,head:0,wave:0,swing:0,magic:0};
// poses: 8 steps, then blow, charge and cast with 4 each
function foCaptainPose(i){if(i<8){const P=foWalk(i,8,{step:84,lift:40,hop:12,sway:.05,side:5});return{...P,hf:[152-P.swing*12,-196-P.wave*6],ha:.42+P.swing*.07,hb:[-142+P.swing*18,-150-P.swing*6],ca:P.swing*.15,head:P.wave*.05,magic:0}}
 return{...FO_STAND,...[
 {hf:[118,-300],ha:-.35,hb:[-120,-170],rot:-.07,f1:[10,0,0],wave:-1},{hf:[74,-392],ha:-1.0,hb:[-96,-150],rot:-.17,by:6,f1:[24,-26,-.3],wave:-1.4,head:-.06},{hf:[176,-118],ha:1.62,hb:[-170,-250],ca:.7,rot:.24,by:14,f1:[34,0,0],f2:[-26,0,0],wave:2,head:.1},{hf:[172,-150],ha:1.15,hb:[-150,-190],rot:.1,f1:[26,0,0],f2:[-14,0,0],wave:1},
 {hf:[104,-176],ha:-.9,hb:[-150,-180],rot:-.1,by:14,f2:[-18,0,0],wave:-1},{hf:[48,-150],ha:-1.75,hb:[-150,-120],rot:.16,by:30,f1:[36,0,0],f2:[-52,0,.3],wave:-1,head:.24},{hf:[30,-170],ha:-1.9,hb:[-130,-250],ca:1.1,rot:.44,by:24,bx:16,f1:[70,-20,-.3],f2:[-64,-14,.7],wave:2.4,head:.2},{hf:[110,-170],ha:-.4,hb:[-150,-180],rot:.16,by:8,f1:[36,0,0],f2:[-20,0,0],wave:1},
 {hf:[166,-300],ha:.1,hb:[-170,-260],ca:1.6,rot:-.03,magic:.35,head:-.06},{hf:[150,-396],ha:-.1,hb:[-164,-384],ca:2.8,rot:-.06,by:-6,magic:1,head:-.14,wave:-1},{hf:[196,-250],ha:.9,hb:[-206,-236],ca:1.6,rot:.06,by:16,f1:[18,0,0],f2:[-18,0,0],magic:1,head:.08,wave:2},{hf:[166,-200],ha:.6,hb:[-160,-180],ca:.6,rot:.02,magic:.3}][i-8]}}

// thick twisted rope along y=f(x)
function foRope(g,x0,x1,f,r,c='#cdb791',d='#8f7a7a'){const p=[];for(let x=x0;x<=x1;x+=6)p.push([x,f(x)]);const go=(w,c,o=0)=>{g.strokeStyle=c;g.lineWidth=w;g.lineCap='round';g.lineJoin='round';g.beginPath();p.forEach(([x,y],i)=>i?g.lineTo(x,y+o):g.moveTo(x,y+o));g.stroke()};
 go(r*2+13,INK);go(r*2,d);go(r*1.25,c,-r*.3);for(let x=x0+r*.5;x<x1-r*.4;x+=r*1.25){const a=f(x),b=f(x+r*.8);line(g,`M${x},${a-r*.95} Q${x+r*.62},${(a+b)/2-r*.25} ${x+r*.66},${b+r*.95}`,4.4)}}
function foThorn(g,x,y,a,s=1){foAt(g,x,y,a,h=>S(h,'M-17,8 C-10,-14 -6,-38 6,-66 C10,-38 16,-14 19,8 C6,14 -6,14 -17,8 Z','#9a6a96','#5f4173',{lw:5.5,sh:[-6,-4]}),s)}
// small broken pieces that fly when something breaks: every frame is one kind of piece
function scrap(id,o){o={ppm:64,...o};const r=drawSheet('shots/'+id,o,'body');note('shots/'+id,{kind:'scrap',id,frames:o.frames,layers:{body:r}})}
