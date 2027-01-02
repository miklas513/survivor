// HUD sheet: the places are those of hud_theme.tres and the scenes
picture('assets/hud/hud',512,512,g=>{
 const at2=(x,y,w,h,f)=>{g.save();g.beginPath();g.rect(x,y,w,h);g.clip();g.translate(x,y);f();g.restore()};
 const circle=(x,y,r)=>{const k=r*.56;return`M${x},${y-r} C${x+k},${y-r} ${x+r},${y-k} ${x+r},${y} C${x+r},${y+k} ${x+k},${y+r} ${x},${y+r} C${x-k},${y+r} ${x-r},${y+k} ${x-r},${y} C${x-r},${y-k} ${x-k},${y-r} ${x},${y-r} Z`};
 // ring of the joystick and the map: rope with brass clamps, arrow at the top
 at2(2,2,255,255,()=>{scRope(g,circle(127.5,129,113),9,'#d9bf94');for(let i=1;i<8;i++){const a=i*TAU/8;icTurned(g,127.5+Math.sin(a)*113,129-Math.cos(a)*113,a+Math.PI/2,1,()=>{S(g,scRect(-7,-10,14,20,.6),...SC.brass,{lw:3.4,sh:[-3,-4]})})}S(g,'M127,3 L143,30 L127,25 L111,30 Z','#ffc93c','#c47f35',{lw:3.6,sh:[-5,-3]})});
 // dark ground of map and joystick, round and without an edge
 at2(262,2,240,240,()=>{const q=g.createRadialGradient(120,120,60,120,120,118);q.addColorStop(0,'#232a55');q.addColorStop(.9,'#1b2140');q.addColorStop(.985,'#1b2140');q.addColorStop(1,'rgba(27,33,64,0)');g.fillStyle=q;g.beginPath();g.arc(120,120,119,0,7);g.fill();s2=5;for(let i=0;i<16;i++)dry(g,qq(60,180),qq(60,180),70,-.5,16,'#8f97cf',.07)});
 const disc=(s,c,e,m)=>{const r=s/2-4;S(g,circle(s/2,s/2,r),e[0],e[1],{lw:4.6,sh:[-6,-6]});S(g,circle(s/2,s/2,r-12),c[0],c[1],{lw:3.8,sh:[5,6]});for(let i=0;i<4;i++){const a=(i+.5)*TAU/4;icDot(g,s/2+Math.cos(a)*(r-6),s/2+Math.sin(a)*(r-6),2.8)}};
 at2(262,262,132,132,()=>disc(132,['#333b74','#232850'],SC.iron));
 at2(400,262,105,105,()=>disc(105,['#a87a58','#70505c'],SC.brass));
 const bar=(w,h,c,e,t)=>{S(g,scRect(3,3,w-6,h-6,.8),e[0],e[1],{lw:4,sh:[-3,-4]});S(g,scRect(3+t,3+t,w-6-2*t,h-6-2*t,.6),c[0],c[1],{lw:3,sh:[3,4]})};
 at2(2,262,144,72,()=>{S(g,scRect(4,4,136,64,1),'#2b3160','#20254c',{lw:4.4,sh:[-4,-6]});scSeam(g,15,11,129,11,'#7b81b8',2.2,13);scSeam(g,15,61,129,61,'#7b81b8',2.2,13);for(const[x,y]of[[10,10],[134,10],[10,62],[134,62]])icDot(g,x,y,3.4,'#a9b1c9')});
 at2(2,340,144,42,()=>bar(144,42,['#232850','#171b3a'],SC.iron,5));
 at2(2,388,120,54,()=>{S(g,scRect(4,4,112,46,1),'#a93c56','#742a4c',{lw:4.4,sh:[-4,-6]});ink(g,scPath(scRect(10,10,100,34,.6),.4),2.6,{c:'#ffc93c',heavy:0})});
 at2(152,262,96,105,()=>{S(g,scRect(4,4,88,97,1.2),'#8d6450','#5f4258',{lw:4.8,sh:[-5,-8],ang:.03});for(const y of[36,68])line(g,`M8,${y} C36,${y-2} 62,${y+2} 88,${y}`,2.6,{taper:0,heavy:0});ink(g,scPath(scRect(9,9,78,87,.7),.4),3,{c:'#c79a6e',heavy:0});for(const[x,y]of[[13,13],[83,13],[13,92],[83,92]])icDot(g,x,y,3.6)});
 at2(2,448,240,60,()=>{for(const s of[0,1]){g.save();if(s){g.translate(240,0);g.scale(-1,1)}S(g,'M44,14 C30,4 16,6 5,12 C18,14 22,20 24,26 L4,30 L24,35 C22,42 16,46 6,49 C18,56 32,54 44,46 Z',...SC.iron,{lw:3.8,sh:[-3,-6]});g.restore()}S(g,scRect(38,9,164,42,.8),...SC.iron,{lw:4,sh:[-3,-5]});S(g,scRect(44,15,152,30,.6),'#232850','#171b3a',{lw:3,sh:[3,4]});for(const x of[38,202]){S(g,`M${x},12 L${x+11},30 L${x},48 L${x-11},30 Z`,'#9a78e0','#57409c',{lw:3.6,sh:[-4,-5]})}});
 const liquid=(y,c,s,l)=>at2(262,y,234,27,()=>{g.fillStyle=c;g.fillRect(0,0,234,27);g.fillStyle=s;g.fillRect(0,18,234,9);s2=y;for(let i=0;i<9;i++)dry(g,qq(0,234),qq(6,20),qq(40,90),0,8,i%2?'#ffffff':s,.3);line(g,'M-4,6 C60,4 150,8 238,6',4,{c:l,taper:0,heavy:0})});
 liquid(400,'#e8506e','#a8305c','#ffb3c0');liquid(430,'#3f9fe8','#2a68b8','#bfe6ff');liquid(460,'#9a5fe0','#5f35a0','#dcc4ff');
},{lw:1,q:.95});
