// Scenery of the hole between the stars
const SSTAR=['#ffe3f2','#b98ad8'],SWOOD=['#a58ba6','#64507e'];
prop('void_crystal',{w:420,h:470,foot:[210,390],upm:150,variants:3,shadow:[1.9,.9],draw:(g,v)=>rimmed(g,4,'#8f84cc',g=>{
 const crust=()=>{for(const[x,y,r,k]of[[-78,14,30,0],[74,18,34,2],[6,26,30,1],[-36,24,20,2]])rock(g,x,y,r,k,'#8a80ba','#544b8a')};
 const cut=(h,x,y,r,t)=>{for(let i=0;i<4;i++){const a=t+i*Math.PI/2;h.fillStyle=i%2?'#d9a4e0':'#b27fd2';h.globalAlpha=.55;h.beginPath();h.moveTo(x,y);h.lineTo(x+Math.sin(a)*r,y-Math.cos(a)*r);h.lineTo(x+Math.sin(a+.78)*r*.36,y-Math.cos(a+.78)*r*.36);h.fill();h.globalAlpha=1;line(h,`M${x},${y} L${x+Math.sin(a)*r*.96},${y-Math.cos(a)*r*.96}`,2.8,{a:.4})}};
 if(v==0){S(g,star4(0,-150,186,.3),...SSTAR,{lw:7,sh:[-6,-8],in(h){cut(h,0,-150,186,.3)}});S(g,star4(0,-150,34,.5),'#fffaf0',null,{lw:3.4})}
 if(v==1){shard(g,-50,6,170,30,-.42,SSTAR,6);shard(g,48,6,140,26,.5,['#f7b9de','#9a5fc0'],6);shard(g,0,12,262,38,.04,SSTAR,6.5);shard(g,26,18,92,20,.24,['#f7b9de','#9a5fc0'],5)}
 if(v==2){S(g,star4(14,-96,150,-.5),...SSTAR,{lw:7,sh:[-6,-8],in(h){cut(h,14,-96,150,-.5)}});shard(g,-86,8,110,20,-.5,['#f7b9de','#9a5fc0'],6);S(g,star4(-58,-196,34,.3),...SSTAR,{lw:5,sh:[-6,-7]})}
 crust()})});
prop('shadow_tree',{w:560,h:580,foot:[270,500],upm:150,variants:3,shadow:[1.7,.8],sway:.008,draw:(g,v)=>{rimmed(g,5,'#b3a8ea',g=>{if(v==1)g.transform(-.96,0,.1,.86,0,0);if(v==2)g.transform(1,0,-.14,.95,0,0);const N='#2f2a6e',D='#1d1a48';
 S(g,'M-60,10 C-40,-10 -34,-40 -32,-80 C-30,-130 -66,-170 -110,-190 L-104,-206 C-66,-196 -36,-176 -18,-152 C-10,-200 0,-250 -18,-300 L-2,-306 C14,-270 20,-240 20,-214 C40,-244 72,-262 108,-268 L112,-252 C72,-238 42,-200 34,-150 C30,-100 30,-40 62,8 C40,0 30,6 18,16 C8,2 -6,2 -18,16 C-30,4 -44,2 -60,10 Z',N,D,{lw:6.5,sh:[-12,-4],in(h){line(h,'M-14,-10 C-6,-60 -6,-100 -10,-140',4,{c:'#8f86dc'});line(h,'M14,-16 C10,-50 12,-90 16,-130',3.4,{c:'#6a60b8'})}});
 // crowns are ink blots that drip
 const blot=(x,y,s)=>{g.save();g.translate(x,y);g.scale(s,s);S(g,'M-84,6 C-104,-20 -80,-50 -54,-46 C-52,-80 -6,-92 16,-70 C44,-90 88,-66 78,-36 C104,-28 104,10 76,16 C74,34 70,50 60,50 C50,48 52,32 46,20 C36,28 26,24 20,18 C18,46 14,74 2,74 C-10,72 -8,44 -12,20 C-26,28 -34,26 -40,20 C-42,38 -48,46 -56,42 C-64,36 -58,20 -62,14 C-70,16 -78,12 -84,6 Z',N,D,{lw:6/s,sh:[-14,-16],in(h){skyIn(h,-76,-70,76,10,11,{haze:4});line(h,'M-66,-22 C-60,-36 -50,-40 -40,-40',6,{c:'#8f86dc'})}});g.restore()};
 blot(-116,-216,.82);blot(122,-280,.9);blot(-6,-330,1.12);
 for(const[x,y,r]of[[-186,-150,7],[70,-180,6],[186,-214,8],[-70,-420,6]])S(g,`M${x-r},${y} a${r},${r} 0 1,1 ${r*2},1 a${r},${r} 0 1,1 ${-r*2},-1 Z`,N,null,{lw:3})});}});
prop('shadow_lantern',{w:380,h:520,foot:[170,450],upm:160,frames:2,fps:3,shadow:[1.5,.75],draw:(g,v,f)=>rimmed(g,4,'#ffe9c4',g=>{
 S(g,'M-74,8 C-70,-20 -40,-34 0,-36 C40,-34 76,-20 78,8 C40,26 -40,26 -74,8 Z','#8a80ba','#544b8a',{lw:6,sh:[-12,-10]});
 S(g,'M-16,-10 C-20,-120 -22,-220 -10,-326 C4,-380 70,-392 104,-350 L92,-336 C66,-362 24,-354 14,-316 C4,-220 10,-120 18,-10 Z',...SWOOD,{lw:6.5,sh:[-9,-4]});for(const y of[-120,-108,-96])line(g,`M-20,${y} L14,${y+7}`,6,{c:'#efe3c4',taper:0});
 line(g,'M98,-346 L96,-318',5,{taper:0});S(g,'M62,-292 C66,-326 126,-328 132,-292 Z',...MINE.brass,{lw:6,sh:[-6,-6]});S(g,'M58,-294 L136,-294 L146,-210 L48,-210 Z','#ffe9ae','#f6b166',{lw:6.5,sh:[-13,-12]});
 S(g,`M97,-214 C70,-228 76,-252 ${90+f*7},-284 C108,-260 124,-236 97,-214 Z`,'#fffbe8',null,{lw:3});line(g,'M78,-294 L74,-210',5,{taper:0});line(g,'M116,-294 L120,-210',5,{taper:0});S(g,'M42,-212 L152,-212 L142,-190 L52,-190 Z',...MINE.brass,{lw:6,sh:[-6,-5]});
 S(g,star4(-4,-44,20,.2),'#ffe3f2','#b98ad8',{lw:4})})});
// wreck parts that hover over the crust
prop('shadow_remains',{w:420,h:340,foot:[210,280],upm:150,variants:3,frames:2,fps:1.4,shadow:[1.5,.6],draw:(g,v,f)=>rimmed(g,4,'#a79be6',g=>{g.translate(0,-34-f*7);
 if(v==0){plank(g,-120,-40,190,.12);plank(g,-60,-110,150,-.34);S(g,'M10,-92 L70,-150 L96,-96 L82,-70 L66,-84 L48,-52 Z','#c98bb8','#7c4a8c',{lw:5,sh:[-6,-8]})}
 if(v==1){for(let k=0;k<5;k++){const a=-.2-k*.62;pipe(g,`M0,-70 L${Math.cos(a)*104},${-70+Math.sin(a)*104}`,13,...SWOOD)}pipe(g,'M80,-82 C74,-170 -40,-190 -76,-96',19,...SWOOD);S(g,'M-24,-70 a24,24 0 1,1 48,2 a24,24 0 1,1 -48,-2 Z',...MINE.brass,{lw:5.5,sh:[-6,-6]});plank(g,-130,-20,110,.3)}
 if(v==2){S(g,'M-84,-118 L46,-136 L64,-16 L-66,0 Z',...SWOOD,{lw:6.5,sh:[-16,-12],ang:0,in(h){for(const k of[0,1,2])line(h,`M${-80+k*6},${-90+k*32} L${54+k*6},${-108+k*32}`,3.4)}});S(g,'M-78,-112 L-56,-116 L56,-22 L36,-18 Z','#8f7596','#54426e',{lw:5});plank(g,20,-176,120,.5);S(g,star4(-110,-130,16,.3),'#fff6df',null,{lw:3.6})}})});
flat('shadow_glow',{w:520,h:520,foot:[260,260],upm:104,ppm:40,draw:g=>lampPool(g,'#ffd9a0',.9)});
// rifts: a hole torn into the paper of the world; the inner part turns
for(const[id,c,s,l]of[['pink','#ff7ac4','#a83c94','#ffd3ec'],['violet','#a86bff','#5b2fb4','#dcc6ff']]){
 flat('rift_'+id+'_core',{w:500,h:500,foot:[250,250],upm:163,draw:g=>{const arm=(t,r0,w,f)=>{let a='',b='';for(let i=0;i<=26;i++){const q=i/26,r=r0*(1-q*.94),u=t+q*4.3,k=w*(1-q)*(1+(i%4==1?.25:0));a+=(i?'L':'M')+(Math.cos(u)*(r+k)).toFixed(1)+','+(Math.sin(u)*(r+k)).toFixed(1);b='L'+(Math.cos(u)*(r-k)).toFixed(1)+','+(Math.sin(u)*(r-k)).toFixed(1)+b}S(g,a+b+'Z',f,null,{lw:0})};
  let d='';for(let i=0;i<30;i++){const a=i/30*TAU,r=222*(1+(i%2?-.04:.03));d+=(i?'L':'M')+Math.cos(a)*r+','+Math.sin(a)*r}S(g,d+'Z','#241f5a',null,{lw:0,in(h){skyIn(h,-210,-210,210,210,26,{haze:5})}});
  for(let k=0;k<3;k++){arm(k*2.1,206,21,s);arm(k*2.1+.16,202,11,c)}arm(.9,150,7,l);arm(3,160,6,l);S(g,star4(0,0,40,.3),'#fff8ef',null,{lw:0})}});
 flat('rift_'+id+'_rim',{w:660,h:660,foot:[330,330],upm:163,draw:g=>{const ring=(r,j,n)=>{let d='';for(let i=0;i<n;i++){const a=i/n*TAU,q=r*(1+(((i*7+j*3)%9)/9-.5)*.12);d+=(i?'L':'M')+(Math.cos(a)*q).toFixed(1)+','+(Math.sin(a)*q).toFixed(1)}return d+'Z'};
  for(let i=0;i<9;i++){const a=i/9*TAU+.3;line(g,`M${Math.cos(a)*250},${Math.sin(a)*250} L${Math.cos(a+.05)*300},${Math.sin(a+.05)*300} L${Math.cos(a-.02)*322},${Math.sin(a-.02)*322}`,7,{c:'#2c2868'})}
  S(g,ring(268,1,34),'#f3ecff','#b9a9e6',{lw:5,sh:[-10,-12]});S(g,ring(238,4,30),c,s,{lw:4,sh:[9,9]});S(g,ring(216,2,28),'#1d1a48',null,{lw:5,in(h){skyIn(h,-200,-200,200,200,18,{haze:3})}});
  // flaps of paper bent outwards
  for(let i=0;i<7;i++){const a=i/7*TAU+.1+(i%2)*.16,w=.2+(i%3)*.07,p=(r,u)=>`${(Math.cos(u)*r).toFixed(1)},${(Math.sin(u)*r).toFixed(1)}`;S(g,`M${p(222,a-w)} L${p(272+(i%4)*9,a+.05)} L${p(224,a+w)} Z`,l,c,{lw:4.6,sh:[-7,-7]})}}})}
