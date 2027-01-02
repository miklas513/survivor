// Pickups, goals, boss spikes, rubble and the scraps of a beaten enemy. 200 units = 1 m.
{const thing=(id,w,h,foot,draw,o={})=>shot(id,{w,h,foot,upm:200,ppm:84,frames:3,fps:5,lw:1.5,draw,...o});
const W='#b98a68',Ws='#76506a',IRON='#8f97b8',IRONs='#555d85',BONE='#f2e6c8',BONEs='#b39bab';
const plankQ=(g,x,y,l,w,a,c=W,s=Ws)=>{g.save();g.translate(x,y);g.rotate(a);S(g,`M0,${-w*.5} L${l*.55},${-w*.58} L${l},${-w*.42} L${l-7},${-w*.05} L${l+5},${w*.2} L${l-4},${w*.5} L${l*.4},${w*.44} L3,${w*.52} L8,0 Z`,c,s,{lw:5,sh:[-3,-w*.28],ang:0});line(g,`M12,${-w*.1} C${l*.3},${-w*.24} ${l*.6},${w*.1} ${l-18},${-w*.08}`,2.6);g.restore()};
// star crumbs
const crumb=(g,i,two)=>{const t=[0,.1,-.08][i];g.save();g.rotate(t);let d='';for(let k=0;k<10;k++){const a=k*Math.PI/5,q=k%2?25:[54,49,56,50,47][k/2|0];d+=(k?'L':'M')+(Math.sin(a)*q).toFixed(1)+','+(-Math.cos(a)*q).toFixed(1)}
 S(g,d+'Z',GOLD,GOLDS,{lw:6,sh:[-9,-9],in(h){if(two){h.fillStyle='#ff6fae';h.beginPath();h.moveTo(4,-80);h.lineTo(80,-80);h.lineTo(80,80);h.lineTo(-14,80);h.lineTo(8,20);h.lineTo(-6,-10);h.fill();h.fillStyle='#b93c86';h.beginPath();h.moveTo(30,80);h.lineTo(80,80);h.lineTo(80,-4);h.lineTo(26,12);h.fill()}}});
 line(g,'M-22,-14 L-8,-30',5.5,{c:'#fff6cf'});if(two)line(g,'M4,-50 L8,20 L-10,44',3.4);g.restore();S(g,star4(40+i*3,-42,[13,18,10][i],.2),'#fff6cf',null,{lw:2.6})};
thing('xp_star',150,150,[75,78],(g,i)=>crumb(g,i),{upm:160});
thing('xp_star_rare',150,150,[75,78],(g,i)=>crumb(g,i,1),{upm:160});
// heart-shaped bottle
thing('health_bottle',230,250,[115,135],(g,i)=>{const y=[0,-3,2][i];
 S(g,'M-18,-62 L-20,-92 L20,-94 L20,-62 Z','#ffd9e2','#c98fb0',{lw:5});S(g,'M-24,-88 C-22,-112 22,-114 25,-90 L20,-82 L-18,-82 Z',W,Ws,{lw:5});
 S(g,'M0,84 C-46,54 -88,16 -76,-28 C-66,-64 -22,-66 0,-38 C22,-68 68,-62 76,-26 C86,18 44,56 0,84 Z','#ffe3ea','#d79bb8',{lw:7,sh:[-10,-10],in(h){S(h,`M-90,${-8+y} C-50,${-20-y} -20,${4+y} 10,${-8-y} C40,${-20+y} 60,${2-y} 92,${-10+y} L80,100 L-80,100 Z`,'#ff5f8d','#c22f6d',{lw:4,sh:[-14,-16]});for(const[x,q,r]of[[-34,22,8],[14,40,6],[36,8+y,9],[-8,8-y,5]]){h.fillStyle='#ffb3c8';h.beginPath();h.arc(x,q,r,0,7);h.fill()}}});
 line(g,'M-54,-30 C-50,-44 -40,-48 -30,-46',7,{c:'#ffffff'});S(g,'M10,-54 L30,-58 L40,-44 L22,-38 Z',PAPER,null,{lw:3});});
// chained crystal
thing('cursed_crystal',260,330,[130,190],(g,i)=>{
 S(g,'M-60,40 L-78,2 L-52,-40 L-30,-8 L-34,50 Z','#a86bea','#5b2fa0',{lw:5.5});S(g,'M44,46 L36,0 L58,-52 L84,-10 L72,42 Z','#a86bea','#5b2fa0',{lw:5.5});
 S(g,'M-40,58 L-50,-40 L-18,-128 L14,-146 L44,-60 L46,44 L8,82 Z','#c48cff','#6a3bb5',{lw:7,sh:[-22,-8]});line(g,'M-18,-126 L-6,-44 L6,76',3.6);line(g,'M-6,-44 L42,-58',3.2);line(g,'M-34,-44 L-20,-92',6,{c:'#f0dcff'});
 for(const[x,y]of[[-16,-16],[20,-20]]){S(g,`M${x-11},${y-6} L${x+10},${y-[2,4,2][i]} L${x},${y+10} Z`,'#ffe7ff',null,{lw:3.2})}
 for(let k=0;k<9;k++){const t=k/8,x=-84+t*168,y=22+Math.sin(t*3.1)*26;g.save();g.translate(x,y);g.rotate(Math.cos(t*3.1)*.5+(k%2?.3:0));const r=k%2?[15,7]:[14,11];g.strokeStyle=INK;g.lineWidth=14;g.beginPath();g.ellipse(0,0,r[0],r[1],0,0,7);g.stroke();g.strokeStyle=k%2?IRON:'#b9c0da';g.lineWidth=6.5;g.stroke();g.restore()}
 S(g,'M-16,44 C-16,32 16,32 17,44 L20,72 L-18,73 Z',IRON,IRONs,{lw:5});S(g,'M-4,52 L5,52 L4,65 L-3,65 Z',INK,null,{lw:0})});
// six bundles of material
const mat=(id,f)=>thing('material_'+id,190,170,[95,92],(g)=>f(g),{frames:1,fps:1});
mat('wood',g=>{plankQ(g,-66,14,128,30,-.12);plankQ(g,-60,-14,122,28,.14,'#c99a72');plankQ(g,-56,-34,110,24,-.05);S(g,'M-14,-50 L8,-52 L12,34 L-10,38 Z',PAPER,'#b9a2a4',{lw:5});line(g,'M8,-50 C30,-70 44,-52 26,-44',5,{c:'#8a7488'})});
mat('stone',g=>{S(g,'M-70,36 L-74,-2 L-42,-30 L-8,-14 L-4,36 Z','#b6b3cc','#77749f',{lw:6});S(g,'M-16,38 L-18,-8 L18,-34 L64,-14 L70,34 Z','#c6c3da','#85829f',{lw:6,sh:[-14,-12]});S(g,'M-38,-22 L-30,-56 L4,-66 L30,-42 L22,-16 L-10,-8 Z','#d6d3e4','#8f8cb0',{lw:6});line(g,'M14,-4 L26,12 L20,24',3);line(g,'M-52,0 L-42,14',3)});
mat('ore',g=>{S(g,'M-70,32 L-64,-20 L-28,-52 L24,-56 L62,-26 L72,26 L30,44 L-36,46 Z','#6f6a8e','#403d63',{lw:7,sh:[-18,-16]});for(const[x,y,r]of[[-32,-18,17],[14,-30,15],[38,6,18],[-8,16,16]])S(g,`M${x-r},${y} L${x-r*.3},${y-r*.9} L${x+r},${y-r*.4} L${x+r*.7},${y+r*.7} L${x-r*.5},${y+r*.8} Z`,'#dfe6f4','#93a0c2',{lw:4,sh:[-4,-5]})});
mat('crystal',g=>{for(const[x,h,w,a]of[[-38,66,20,-.45],[40,70,21,.42],[0,104,26,.02]]){g.save();g.translate(x*.55,42);g.rotate(a);S(g,`M${-w},0 L${-w},${-h*.66} L${-w*.2},${-h} L${w},${-h*.7} L${w},0 L0,10 Z`,'#bfe0f6','#7c9dcf',{lw:5.5,sh:[-w*.8,0]});line(g,`M${-w*.2},${-h} L${-w*.1},-6`,3);line(g,`M${-w*.6},-10 L${-w*.6},${-h*.5}`,4,{c:'#ffffff'});g.restore()}S(g,'M-56,50 C-30,34 34,34 60,50 C34,62 -30,62 -56,50 Z','#77749f','#4c4a72',{lw:5})});
mat('herbs',g=>{for(const[x,y,a,c]of[[-30,-22,-.7,'#6fb85c'],[32,-22,.7,'#7cc765'],[-12,-44,-.25,'#9fe07a'],[14,-42,.28,'#8ad06a']]){g.save();g.translate(x*.4,20);g.rotate(a);line(g,'M0,20 L0,-40',6);S(g,'M0,-20 C-26,-36 -22,-74 0,-92 C24,-72 24,-36 0,-20 Z',c,'#3f8a5a',{lw:5,sh:[-6,-4]});line(g,'M0,-26 L0,-72',2.8);g.restore()}S(g,'M-22,14 C-10,8 12,8 24,14 L20,34 C8,40 -10,40 -20,34 Z','#e25b7a','#99386a',{lw:5});line(g,'M20,22 C40,20 46,34 34,42',5,{c:'#e25b7a'});S(g,'M-10,40 L-22,60 L0,50 L16,62 L12,38 Z','#6fb85c','#3f8a5a',{lw:4.5})});
mat('leather',g=>{S(g,'M-72,-18 C-60,-44 50,-52 70,-26 L74,22 C50,44 -54,46 -74,24 Z','#c98656','#7d4a58',{lw:6.5,sh:[-8,-18]});S(g,'M48,-34 C76,-34 84,8 60,30 C42,34 34,-20 48,-34 Z','#e2a878','#9a5f5c',{lw:5.5});line(g,'M56,-20 C66,-14 64,8 56,14 C48,8 50,-6 56,-6',3);S(g,'M-38,-44 L-18,-46 L-14,40 L-36,42 Z',PAPER,'#b9a2a4',{lw:4.5});for(const y of[-24,-6,12])line(g,`M-62,${y} L-50,${y-3}`,3,{c:PAPER})});
// paper lantern of a shrine, painted nearly white so that the blessing colours it
thing('shrine_lamp',190,260,[95-262,130+340],(g,i)=>{g.translate(262,-340);const a=[-.05,0,.05][i];g.save();g.translate(0,-80);g.rotate(a);g.translate(0,80);line(g,'M0,-122 L0,-76',6,{taper:0});
 S(g,'M-26,-74 L28,-76 L32,-60 L-30,-58 Z','#6b6f90','#454a70',{lw:5});S(g,'M-34,-58 C-62,-26 -62,26 -32,54 L34,54 C64,24 62,-28 36,-58 Z','#ffffff','#b9b6c8',{lw:7,sh:[-16,-8]});
 for(const y of[-34,-8,18])line(g,`M${-50+Math.abs(y+6)*.3},${y} C-20,${y+10} 22,${y+10} ${52-Math.abs(y+6)*.3},${y}`,3.2,{c:'#8d88a8'});S(g,`M0,${-28} C16,-8 18,10 ${[2,0,-2][i]},24 C-18,12 -16,-8 0,-28 Z`,'#ffffff',null,{lw:3.4});
 S(g,'M-28,54 L30,54 L26,70 L-24,70 Z','#6b6f90','#454a70',{lw:5});line(g,'M0,70 L-4,98',6,{c:'#d9d6e6'});g.restore()});
// lid of the chest: closed, lifted, open, wide open. Its foot is the upper edge of the chest
thing('chest_lid',480,330,[240,250+138],(g,i)=>{g.translate(0,-138);const L='#a8664c',Ls='#5f3650';if(i<2){const y=i?-26:0;g.save();g.translate(0,y);g.rotate(i?-.05:0);if(i)S(g,'M-170,20 L170,20 L166,40 L-166,40 Z',INK,null,{lw:0});
 S(g,'M-184,26 C-192,-34 -160,-84 -96,-94 C-30,-102 40,-102 100,-92 C160,-82 192,-36 184,26 C60,36 -60,36 -184,26 Z',L,Ls,{lw:8,sh:[-10,-26]});for(const q of[-50,-14])line(g,`M-172,${q} C-60,${q-10} 60,${q-10} 174,${q}`,3.6);
 for(const x of[-122,104])S(g,`M${x},-92 L${x+28},-95 L${x+32},30 L${x-4},31 Z`,IRON,IRONs,{lw:5,sh:[-8,-4]});
 for(const s of[-1,1]){S(g,`M${s*64-24},-30 C${s*64-22},-46 ${s*64+22},-46 ${s*64+24},-28 C${s*64+20},-8 ${s*64-20},-8 ${s*64-24},-30 Z`,'#fff3d2','#c9b29a',{lw:5});g.fillStyle=INK;g.beginPath();g.ellipse(s*58,-24,7,9,0,0,7);g.fill();S(g,`M${s*26},-32 L${s*100},-62 L${s*104},-46 L${s*30},-14 Z`,Ls,null,{lw:5})}g.restore()}
 else{const k=i==2?.75:1;g.save();g.scale(1,k);S(g,'M-178,16 C-196,-60 -186,-150 -160,-176 C-60,-194 60,-194 160,-176 C188,-150 196,-60 178,16 Z',L,Ls,{lw:8,sh:[-12,-12]});S(g,'M-152,10 C-164,-50 -156,-126 -138,-148 C-50,-160 50,-160 138,-148 C158,-126 164,-50 152,10 Z','#5f3650','#3a2547',{lw:5.5});for(const x of[-96,70])S(g,`M${x},-158 L${x+26},-160 L${x+28},8 L${x-2},10 Z`,IRONs,'#3b4268',{lw:4.5});g.restore();
  S(g,'M-150,26 C-130,-20 -96,-10 -76,-34 C-46,-58 -18,-34 6,-52 C40,-62 56,-22 92,-28 C126,-26 140,0 150,26 Z',GOLD,GOLDS,{lw:6.5,sh:[-10,-14]});for(const[x,y,r]of[[-70,-16,17],[-14,-26,19],[52,-14,18],[104,2,14],[-116,6,14]])S(g,`M${x-r},${y} C${x-r},${y-r*1.2} ${x+r},${y-r*1.2} ${x+r},${y} C${x+r},${y+r} ${x-r},${y+r} ${x-r},${y} Z`,'#ffe08a',GOLDS,{lw:4,sh:[-4,-5]});S(g,star4(-6,-96*k-10,30,.1),'#fff6cf',null,{lw:4});S(g,star4(86,-74*k,18,.3),'#fff6cf',null,{lw:3.4})}},{frames:4,fps:0,layer:-1.5});
// whirl in the broken gate
thing('portal_rift',420,500,[210,250+290],(g,i)=>{g.translate(0,-290);g.scale(1,1.2);const t=i/4*TAU/3;S(g,wob2(182,t),'#3a1c6e','#1d1040',{lw:8,sh:[18,18]});for(let a=0;a<3;a++){const b=t+a*TAU/3,p=[];for(let k=0;k<=70;k++){const q=k/70,r=168*(1-q)+10,z=b+q*4.4;p.push([Math.cos(z)*r,Math.sin(z)*r])}ink(g,p,30,{taper:1,c:'#8a45e0',heavy:0});ink(g,p.map(([x,y])=>[x*.93,y*.93]),13,{taper:1,c:'#d9a8ff'})}S(g,star4(0,0,40,t),'#f6e6ff',null,{lw:4})},{frames:4,fps:9,layer:-1.5});
// broken ship's gate around the whirl
const P1='#8d6f86',P1s='#54406a';
prop('portal',{w:800,h:820,foot:[400,770],upm:200,ppm:72,variants:1,shadow:[2.9,1.1],mirror:false,lw:1.5,draw:g=>{
 S(g,'M-150,10 L-250,-40 L-284,-200 L-268,-390 L-196,-540 L-60,-620 L40,-604 L30,-500 L-60,-490 L-150,-420 L-186,-300 L-170,-150 L-110,-60 Z',P1,P1s,{lw:9,sh:[-22,-20]});
 S(g,'M150,14 L246,-30 L296,-170 L280,-330 L236,-420 L262,-470 L196,-500 L130,-560 L84,-500 L120,-440 L176,-340 L188,-210 L160,-110 L104,-56 Z',P1,P1s,{lw:9,sh:[-26,-16]});
 for(const[x,y,x2,y2]of[[-270,-250,-190,-240],[-262,-400,-180,-360],[-200,-536,-140,-440],[-254,-120,-160,-130],[286,-250,188,-240],[262,-420,150,-390],[250,-90,150,-100],[-60,-616,-56,-496]])line(g,`M${x},${y} L${x2},${y2}`,5.5);
 for(const[x,y]of[[-236,-190],[-226,-320],[-170,-470],[240,-200],[228,-320],[-210,-80]]){S(g,`M${x-13},${y} C${x-12},${y-16} ${x+12},${y-16} ${x+13},${y} C${x+12},${y+15} ${x-12},${y+15} ${x-13},${y} Z`,IRON,IRONs,{lw:4})}
 plankQ(g,-322,-330,190,44,.5,'#c29a86','#76506a');plankQ(g,150,-560,170,42,-.6,'#c29a86','#76506a');plankQ(g,-190,6,380,54,-.03,'#a98398','#604a72');
 S(g,'M-30,-620 C-50,-690 10,-720 46,-680 C60,-650 50,-620 34,-602 Z',BONE,BONEs,{lw:7});S(g,'M-14,-664 L8,-660 L2,-640 L-14,-644 Z',INK,null,{lw:0});S(g,'M20,-658 L40,-662 L38,-642 L24,-640 Z',INK,null,{lw:0});
 for(let k=0;k<6;k++){g.save();g.translate(262+Math.sin(k)*4,-410+k*34);g.rotate(k%2?.1:1.5);g.strokeStyle=INK;g.lineWidth=15;g.beginPath();g.ellipse(0,0,19,11,0,0,7);g.stroke();g.strokeStyle=IRON;g.lineWidth=7;g.stroke();g.restore()}
 S(g,'M-300,16 L-250,-36 L-180,-20 L-150,24 Z','#9c93b8','#5f5788',{lw:6});S(g,'M170,22 L196,-26 L260,-36 L310,18 Z','#9c93b8','#5f5788',{lw:6})}});
// old figurehead that holds up a lamp
prop('shrine',{w:640,h:640,foot:[300,590],upm:200,ppm:72,variants:1,shadow:[2.2,1],mirror:false,lw:1.5,draw:g=>{
 S(g,'M-196,10 L-170,-44 L-96,-60 L96,-62 L172,-42 L198,10 C80,30 -80,30 -196,10 Z','#a49fc0','#625c8c',{lw:8,sh:[-10,-20]});line(g,'M-90,-56 L-104,14',4);line(g,'M30,-60 L36,20',4);line(g,'M116,-56 L128,12',4);
 S(g,'M-92,-40 C-110,-140 -96,-210 -60,-270 L60,-276 C92,-210 104,-140 92,-40 C40,-22 -40,-22 -92,-40 Z','#c79a72','#7f5a6e',{lw:8,sh:[-26,-10]});
 line(g,'M-50,-240 C-66,-170 -60,-110 -52,-50',4);line(g,'M4,-200 C-2,-140 6,-90 0,-40',4);line(g,'M54,-230 C66,-170 62,-110 52,-52',4);
 S(g,'M-118,-96 C-50,-64 50,-64 116,-98 L120,-66 C50,-32 -50,-32 -122,-64 Z',PAPER,'#b39bab',{lw:6});for(const x of[-84,-44,0,44,84])line(g,`M${x-8},-72 L${x+8},-50`,3.6,{c:'#8a7488'});
 // beard, face, hat
 S(g,'M-70,-350 C-84,-300 -60,-226 -30,-236 L-18,-196 L2,-228 L24,-190 L36,-236 C66,-230 84,-300 70,-352 Z','#efe3c4','#b39bab',{lw:7,sh:[-12,-12]});line(g,'M-22,-300 C-26,-270 -20,-250 -18,-226',3.4);line(g,'M22,-300 C28,-270 22,-250 24,-222',3.4);
 S(g,'M-62,-364 C-66,-320 -30,-298 2,-298 C34,-298 66,-320 62,-366 Z','#d7ab80','#8d6478',{lw:6.5});line(g,'M-40,-346 L-14,-342',5.5);line(g,'M16,-342 L42,-347',5.5);S(g,'M-10,-342 L12,-342 L18,-316 L-14,-314 Z','#c79a72','#7f5a6e',{lw:4.5});
 S(g,'M-112,-362 C-90,-402 -60,-440 -4,-444 C52,-442 92,-404 114,-364 C70,-380 40,-372 0,-368 C-44,-372 -70,-380 -112,-362 Z','#8a5f6c','#523a5c',{lw:7.5,sh:[-8,-18]});S(g,'M-16,-418 L2,-430 L20,-416 L4,-398 Z',GOLD,GOLDS,{lw:4});
 // broken arm and the arm that carries the hook
 S(g,'M-70,-262 C-110,-256 -132,-220 -128,-186 L-112,-196 L-100,-176 C-96,-206 -80,-222 -62,-224 Z','#c79a72','#7f5a6e',{lw:7});
 S(g,'M58,-268 C96,-276 130,-312 150,-360 L186,-352 C172,-292 124,-230 70,-222 Z','#c79a72','#7f5a6e',{lw:7.5,sh:[-6,-12]});S(g,'M140,-356 C136,-392 164,-410 190,-396 C206,-376 196,-350 176,-342 Z','#d7ab80','#8d6478',{lw:6.5});
 line(g,'M160,-360 C168,-440 196,-500 246,-500 C280,-498 284,-470 268,-456',15,{taper:0});line(g,'M160,-360 C168,-440 196,-500 246,-500 C280,-498 284,-470 268,-456',7,{c:IRON,taper:0})}});
// sea chest without its lid
prop('treasure_chest',{w:480,h:250,foot:[240,215],upm:200,ppm:84,variants:1,shadow:[2.1,.9],mirror:false,lw:1.5,draw:g=>{S(g,'M-182,-142 C-60,-134 60,-134 182,-142 L172,0 C60,14 -60,14 -172,0 Z','#8f5346','#532f4c',{lw:8,sh:[-10,-22]});line(g,'M-172,-96 C-60,-88 60,-88 174,-96',3.8);line(g,'M-170,-46 C-60,-38 60,-38 170,-46',3.8);
 for(const x of[-122,104])S(g,`M${x-4},-140 L${x+32},-142 L${x+28},8 L${x},8 Z`,IRON,IRONs,{lw:5,sh:[-8,-4]});
 S(g,'M-60,-104 C-30,-84 30,-84 62,-106 L54,-58 C24,-44 -24,-44 -52,-58 Z',INK,null,{lw:0});for(const[x,y,q]of[[-40,-92,1],[-16,-86,1],[10,-86,1],[34,-91,1],[-28,-54,-1],[0,-50,-1],[28,-55,-1]])S(g,`M${x-11},${y} L${x+12},${y} L${x},${y+q*19} Z`,'#f7efd8',null,{lw:2.4});
 S(g,'M-20,-44 L22,-45 L24,-14 C10,-6 -12,-6 -22,-14 Z',GOLD,GOLDS,{lw:5});S(g,'M-5,-34 L7,-34 L5,-18 L-4,-18 Z',INK,null,{lw:0})}});
// what comes out of the ground when a boss strikes: three versions each
const HOT='#ff5a2e',spike=(id,f,o={})=>prop(id,{w:300,h:430,foot:[150,380],upm:200,ppm:64,variants:3,shadow:null,lw:1.5,draw:(g,v)=>{f(g,v);S(g,'M-74,10 L-56,-26 L-34,-4 L-16,-36 L6,-2 L30,-34 L42,-4 L66,-24 L78,10 C40,26 -40,26 -74,10 Z',HOT,'#b02452',{lw:6,sh:[-4,-10]})},...o});
spike('boss_spike',(g,v)=>{const a=[-.1,.12,.02][v];g.rotate(a);S(g,['M-44,0 L-38,-150 L-52,-210 L-16,-250 L2,-330 L22,-262 L30,-200 L44,-150 L42,0 Z','M-42,0 L-44,-190 L-20,-240 L-8,-320 L18,-280 L24,-210 L50,-236 L42,0 Z','M-46,0 L-30,-170 L-36,-250 L4,-340 L10,-240 L34,-220 L46,0 Z'][v],W,Ws,{lw:8,sh:[-20,-8]});line(g,'M-14,-20 C-18,-90 -8,-150 -6,-230',4);line(g,'M18,-30 C22,-90 14,-120 18,-180',4);S(g,'M-50,-96 L48,-112 L50,-82 L-48,-64 Z',IRON,IRONs,{lw:5.5})});
spike('tomb_stake',(g,v)=>{const a=[-.08,.1,0][v];g.rotate(a);S(g,'M-44,0 L-46,-110 L44,-114 L46,0 Z','#d3b27c','#8f6b64',{lw:8,sh:[-18,-6]});S(g,'M-40,-122 L-36,-220 L36,-224 L42,-124 Z','#e2c48c','#9a7468',{lw:8,sh:[-16,-6]});S(g,'M-34,-232 L-26,-300 C-14,-340 16,-340 26,-302 L34,-234 Z','#ecd6a4','#a8826c',{lw:8,sh:[-14,-6]});S(g,'M-18,-296 C-10,-322 12,-322 18,-298 L16,-274 L-16,-272 Z',IRON,IRONs,{lw:5});for(const y of[-116,-228])S(g,`M-50,${y-8} L50,${y-12} L48,${y+10} L-48,${y+12} Z`,IRONs,'#3b4268',{lw:5})});
spike('hell_stake',(g,v)=>{const s=v==1?-1:1;g.scale(s,1);g.rotate([.06,.1,-.06][v]);S(g,'M-20,0 L-16,-210 L16,-212 L20,0 Z','#585c80','#33365a',{lw:7.5,sh:[-10,-4]});S(g,'M-18,-200 C-64,-210 -76,-260 -58,-300 C-46,-270 -30,-256 -12,-252 L-10,-330 L4,-368 L18,-328 L16,-250 C40,-256 52,-276 58,-306 C84,-256 60,-208 18,-200 Z','#ff8a4a','#b8324e',{lw:8,sh:[-10,-20]});line(g,'M2,-340 L2,-250',6,{c:'#ffe08a'})});
// pieces of broken things, tinted by the level
thing('rubble',170,130,[85,65],(g,i)=>{const A='#f4f1f6',B='#a7a2b8';[()=>plankQ(g,-60,0,118,34,-.1,A,B),()=>S(g,'M-36,-30 L8,-44 L42,-14 L34,28 L-10,38 L-44,12 Z',A,B,{lw:6,sh:[-10,-10]}),()=>{S(g,'M-40,-20 L-14,-42 L24,-38 L44,-6 L22,32 L-18,36 L-42,12 Z',A,B,{lw:6});S(g,'M-14,-10 C-6,-20 12,-18 16,-4 C16,12 -4,16 -12,6 Z',INK,null,{lw:0})},()=>S(g,'M-56,14 L-20,-22 L52,-30 L20,2 L40,16 L-8,26 Z',A,B,{lw:6})][i]()},{frames:4,fps:0,scattered:true});
// scraps of paper and ink when an enemy is beaten; played once
thing('scraps',520,460,[260,250],(g,i)=>{const r=[46,104,150,182,204][i],q=[1.15,1,.82,.6,.36][i];if(i<2){S(g,burst(0,0,[74,58][i],[40,34][i],9,i*.3),'#fff6e2',null,{lw:6});}
 for(let k=0;k<9;k++){const a=k*TAU/9+.35*(k%3),d=r*(.72+.28*((k*37)%10)/10),x=Math.cos(a)*d*1.1,y=Math.sin(a)*d*.85+i*i*2.2;g.save();g.translate(x,y);g.rotate(a*2+i*.7);g.scale(q,q);if(k%3==2){S(g,'M-13,-6 C-6,-18 14,-14 15,0 C14,14 -8,16 -14,6 Z',INK,null,{lw:0})}else S(g,k%3?'M-20,-14 L16,-18 L22,10 L-4,18 L-24,8 Z':'M-22,8 L-4,-20 L20,-6 L12,18 Z',k%2?'#efe3c4':'#fffaf0','#b9a2b0',{lw:5,sh:[-4,-5]});g.restore()}},{frames:5,fps:0,flock:true});
}
// tinted disc behind a found item
picture('effects/loot_halo',256,256,g=>{g.translate(128,128);S(g,burst(0,0,116,92,16,.1),'#ffffff','#d9d4e4',{lw:0});ink(g,arcPts(84,-2,4.1,2,3),5,{taper:1,c:'#8d88a8'})});
