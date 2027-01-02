// Scenery of the drill island
const MR=MINE.rock,MRL=['#b9aec6','#7c729c'];
prop('rock_pillar',{w:560,h:600,foot:[280,425],upm:130,variants:4,shadow:null,mirror:true,draw:(g,v)=>{
 if(v%2){skyHole(g,192,146,{lip:['#c9bcd2','#84789f'],wall:'#5f5686',sky:['#f0c9c6','#8f97d8'],in(h){for(const[x,y,s]of v==1?[[-60,40,1],[70,84,.8]]:[[50,20,.9],[-70,80,1.1]]){h.fillStyle='#eef0ff';h.beginPath();h.moveTo(x-50*s,y);h.bezierCurveTo(x-50*s,y-26*s,x-16*s,y-34*s,x-4*s,y-22*s);h.bezierCurveTo(x+10*s,y-40*s,x+44*s,y-28*s,x+52*s,y);h.closePath();h.fill()}}});
  // what is left of the railing
  const post=(x,y,h,t)=>grp(g,x,y,0,0,t,()=>S(g,`M${x-9},${y+4} L${x-8},${y-h} L${x+9},${y-h-5} L${x+10},${y+4} Z`,...MINE.wood,{lw:4.6,sh:[-6,-3]}));
  pipe(g,v==1?'M-176,-132 Q-120,-62 -56,-196 M-56,-196 Q-10,-150 16,-96':'M176,-132 Q110,-70 50,-196',7,'#e6dcc6',null,{ol:6});post(-178,-74,76,-.12);post(-54,-128,82,.06);if(v==3)post(176,-76,74,.16);else{post(120,-112,44,.5)}
  rock(g,186,74,30,0,...MRL);rock(g,154,106,20,2,...MRL);rock(g,-190,58,24,1,...MRL);return}
 // drill core: a round column with the layers of the island
 S(g,'M-196,24 C-206,-30 -150,-60 0,-62 C150,-60 204,-26 196,26 C150,62 70,74 0,74 C-80,74 -160,60 -196,24 Z',...MR,{lw:6,sh:[-16,-18]});
 const H=v?-236:-290;S(g,`M-140,8 C-150,-80 -134,-160 -138,${H} C-80,${H-44} 80,${H-46} 138,${H-4} C146,-150 136,-70 144,6 C90,44 -90,46 -140,8 Z`,...MRL,{lw:7,sh:[-44,-16],in(h){
  for(const[y,k,c,s]of[[-54,40,'#8d80ad','#5f5588'],[-142,26,'#d8c3bd','#a08aa4'],[-206,34,'#9c84ae','#665690']])S(h,`M-180,${y} Q0,${y+52} 180,${y-4} L180,${y+k-4} Q0,${y+k+54} -180,${y+k} Z`,c,s,{lw:3,sh:[-50,-4]});
  for(const[x,y]of[[-70,-96],[30,-110],[86,-168],[-30,-180]])line(h,`M${x},${y} l14,16 l-6,14`,3.4);shard(h,-84,-22,44,12,-.4,MINE.gem,3.6);shard(h,-60,-20,62,13,.1,MINE.gem,3.6)}});
 S(g,`M-138,${H} C-132,${H-44} 130,${H-48} 138,${H-4} C130,${H+36} -130,${H+40} -138,${H} Z`,'#cfc4d8','#a396b8',{lw:6,sh:[-14,-10],in(h){line(h,`M-90,${H-4} Q0,${H+20} 84,${H-6}`,3.2);line(h,`M-50,${H-12} Q4,${H+4} 50,${H-12}`,3)}});
 if(!v){drill(g,10,H-76,20,H+6,46,.3);pipe(g,`M10,${H-76} L6,${H-116}`,17,...MINE.brass,{cap:'butt'});line(g,`M-12,${H-100} L30,${H-104}`,6)}else{rock(g,-50,H-16,34,1,...MRL);rock(g,8,H-20,26,0,...MRL);shard(g,48,H-2,66,15,.35);shard(g,74,H+4,40,10,.8)}
 rock(g,-176,44,32,0,...MRL);rock(g,170,50,38,2,...MRL);rock(g,128,70,20,1,...MRL)}});
prop('crystal_cluster',{w:380,h:400,foot:[190,330],upm:150,variants:3,shadow:[1.9,.9],draw:(g,v)=>{if(v==1)DEF=(x,y)=>[-x*.95,y*.86];if(v==2)DEF=(x,y)=>[x*1.06,y*1.06];
 shard(g,-52,0,150,26,-.5);shard(g,58,2,138,25,.48);shard(g,-16,6,236,36,-.1);shard(g,40,12,176,28,.2);shard(g,-84,14,82,18,-.9);shard(g,92,16,74,17,.95);shard(g,-34,18,104,22,-.26,['#ffb9de','#b85fa8']);shard(g,10,22,84,19,.14,['#ffb9de','#b85fa8']);
 rock(g,-76,18,34,0);rock(g,70,20,38,2);rock(g,-10,28,32,1)}});
prop('mine_cart',{w:460,h:330,foot:[230,260],upm:150,variants:2,shadow:[2.2,1],draw:(g,v)=>{if(v)DEF=(x,y)=>[x*.96,y*1.06];
 for(const[x,y,r,k]of[[126,8,34,0],[164,18,24,1],[96,22,28,2],[140,34,20,1]])rock(g,x,y,r,k);shard(g,112,0,52,13,.7);
 const wheel=(x,y)=>{S(g,`M${x-30},${y} C${x-32},${y-40} ${x+30},${y-42} ${x+32},${y} C${x+30},${y+34} ${x-28},${y+34} ${x-30},${y} Z`,...MINE.steel,{lw:5.4,sh:[-8,-8]});for(const q of[0,1.05,2.1])line(g,`M${x+Math.cos(q)*24},${y+Math.sin(q)*24} L${x-Math.cos(q)*24},${y-Math.sin(q)*24}`,4);S(g,`M${x-9},${y} a9,9 0 1,1 18,1 a9,9 0 1,1 -18,-1 Z`,...MINE.brass,{lw:3.4})};
 grp(g,0,0,-20,0,.3,()=>{wheel(-112,-124);S(g,'M-134,-104 C-60,-120 40,-124 92,-112 L124,14 C60,34 -70,36 -122,26 Z',...MINE.rust,{lw:6.6,sh:[-20,-16],in(h){S(h,'M-150,-104 L110,-124 L116,-98 L-150,-78 Z',...MINE.steel,{lw:4,sh:[-5,-5]});S(h,'M-140,10 L140,-6 L150,20 L-140,40 Z',...MINE.steel,{lw:4,sh:[-5,-5]});line(h,'M-50,-90 L-46,14',3.4);line(h,'M34,-98 L44,6',3.4);for(const[x,y,l]of[[-92,-66,34],[4,-50,30],[70,-60,26]])line(h,`M${x},${y} l3,${l}`,8,{c:'#e09a5c'})}});rivets(g,[[-120,-90],[-60,-97],[0,-102],[60,-107],[-104,22],[-40,20],[30,14]],3.4);
  S(g,'M92,-112 C118,-100 136,-20 124,14 C104,6 84,-70 92,-112 Z',MINE.dark,null,{lw:5.4});wheel(-78,-142)});rock(g,112,26,26,0);line(g,'M-170,26 L-120,28',5,{c:'#67495a'})}});
prop('mine_lamp',{w:260,h:420,foot:[120,370],upm:160,frames:2,fps:3,shadow:[.7,.4],draw:(g,v,f)=>{S(g,'M-12,4 L-10,-240 L8,-256 L14,4 Z',...MINE.wood,{lw:5.4,sh:[-8,-3]});pipe(g,'M0,-232 Q50,-272 62,-226',9,...MINE.steel);rock(g,-16,4,20,0);rock(g,14,8,16,2);line(g,'M-12,-90 L14,-80',5,{c:'#e6dcc6',taper:0});line(g,'M-12,-102 L14,-92',5,{c:'#e6dcc6',taper:0});
 S(g,'M36,-206 C40,-226 84,-228 90,-206 Z',...MINE.steel,{lw:5});S(g,'M34,-206 L92,-206 L86,-130 L40,-130 Z','#ffe0a0','#f3ab62',{lw:5.4,sh:[-9,-9]});S(g,`M63,-136 C44,-146 50,-164 ${58+f*5},-190 C68,-172 82,-156 63,-136 Z`,'#fff6dc',null,{lw:2.4});line(g,'M48,-206 L50,-130',4,{taper:0});line(g,'M78,-206 L76,-130',4,{taper:0});S(g,'M30,-132 L96,-132 L90,-116 L36,-116 Z',...MINE.steel,{lw:5})}});
// light of a lamp on the floor, brushed on
flat('mine_glow',{w:520,h:520,foot:[260,260],upm:104,ppm:40,draw:g=>lampPool(g,'#ffe3b8')});
// powder keg with a worried face; its fuse glimmers
prop('explosive_barrel',{w:300,h:360,foot:[150,300],upm:150,frames:3,fps:6,shadow:[1.5,.75],mirror:true,draw:(g,v,f)=>{keg(g,0,4,150,176,'#cf5a4a','#8a3352',MINE.steel);
 S(g,'M-62,-174 C-58,-190 56,-194 64,-176 C56,-160 -54,-158 -62,-174 Z','#a8484a','#743050',{lw:5,sh:[-8,-4]});
 // face
 for(const[x,r]of[[-28,19],[26,22]]){S(g,`M${x-r},-112 C${x-r},${-112-r*1.3} ${x+r},${-114-r*1.3} ${x+r},-112 C${x+r},${-110+r*1.1} ${x-r},${-110+r*1.1} ${x-r},-112 Z`,'#fff6e6','#d9c5d6',{lw:4.4,sh:[-3,5]});g.fillStyle=INK;g.beginPath();g.ellipse(x+3,-118,5,7,0,0,7);g.fill()}
 line(g,'M-52,-132 Q-36,-148 -18,-146',6.5);line(g,'M52,-138 Q36,-152 16,-148',6.5);
 S(g,'M-30,-58 C-22,-76 -10,-64 0,-72 C10,-80 20,-64 32,-74 C36,-52 20,-44 2,-44 C-16,-42 -30,-46 -30,-58 Z','#fff6e6','#d9c5d6',{lw:4.4,sh:[0,-5]});line(g,'M-26,-58 Q-8,-64 2,-58 T32,-62',3);
 S(g,'M62,-142 C74,-130 74,-118 64,-116 C54,-118 54,-130 62,-142 Z','#dfeaff','#9fb0dc',{lw:3});
 // fuse
 pipe(g,'M4,-178 C2,-208 34,-204 30,-236',7,'#e6dcc6','#a79bb4',{ol:6});const q=[1,1.25,.85][f];S(g,star4(31,-250,26*q,f*.5),'#ff8a3c',null,{lw:4});trace(g,sample(star4(31,-250,13*q,f*.5+.3)));g.fillStyle='#fff3c4';g.fill()}});
// what flies away when a keg bursts
shot('keg_scrap',{w:130,h:130,foot:[65,65],upm:200,frames:3,fps:.01,spin:7,draw:(g,i)=>{if(i==2)S(g,'M-40,-8 Q0,-22 40,-6 L38,8 Q0,-6 -40,8 Z',...MINE.steel,{lw:5});else S(g,i?'M-44,-10 L30,-16 L40,4 L-30,14 Z':'M-36,-14 L24,-10 L44,8 L-40,12 L-26,0 Z','#cf5a4a','#8a3352',{lw:5,sh:[-4,-6]})}});
// wall: drilled rock with timber supports
{const face=(g,w,h,v)=>{const n=Math.round(w/88);let top='';for(let i=0;i<=n;i++)top+=`L${(i/n*w).toFixed(0)},${(-h-rr(-8,40)*(i%n?1:.2)).toFixed(0)} `;
 S(g,`M-9,9 L-9,${-h} ${top} L${w+9},${-h} L${w+9},9 Z`,'#a398b8','#675d8e',{lw:6,sh:[-10,-30],ang:-1.2,in(k){
  for(let i=0;i<w/150;i++){const x=rr(0,w),y=rr(-h*.9,-40);S(k,`M${x-70},${y} L${x-20},${y-rr(26,50)} L${x+60},${y-rr(20,40)} L${x+90},${y+rr(6,30)} L${x+10},${y+rr(28,50)} Z`,R()<.5?'#b5abc7':'#9388ac',null,{lw:0})}
  k.fillStyle='#564c80';k.globalAlpha=.55;k.beginPath();k.moveTo(-20,20);for(let x=-20;x<w+60;x+=46)k.lineTo(x,-rr(22,52));k.lineTo(w+40,20);k.fill();k.globalAlpha=1;
  for(let i=0;i<w/170;i++){const x=rr(20,w-20),y=rr(-h*.9,-70);line(k,`M${x},${y} l${rr(-20,26)},${rr(24,44)} l${rr(-20,20)},${rr(20,40)}`,4.4)}}});
 for(const x of[3,w-3])line(g,`M${x},0 L${x},${-h+4}`,7,{taper:0});if(w>600){for(const[x,y]of v?[[300,-250],[372,-180],[1180,-240],[1500,-150]]:[[520,-230],[590,-160],[1330,-250],[1400,-170],[250,-140]])S(g,`M${x-26},${y} C${x-26},${y-32} ${x+24},${y-34} ${x+26},${y} C${x+24},${y+28} ${x-24},${y+28} ${x-26},${y} Z`,'#493f72',null,{lw:5});
  const X=v?800:1040;shard(g,X,-96,86,22,-.5);shard(g,X+34,-90,120,26,.1);shard(g,X+72,-96,70,18,.6);rock(g,X+34,-84,40,0,...MRL);
  for(const x of v?[150,620,1060,1660]:[90,760,1210,1730]){S(g,`M${x-24},2 L${x-20},${-h+14} L${x+22},${-h+10} L${x+25},2 Z`,...MINE.wood,{lw:5.4,sh:[-12,-3],ang:-1.5,in(k){line(k,`M${x-6},-20 L${x-4},${-h+40}`,3);line(k,`M${x-22},-150 l46,-6 M${x-22},-162 l46,-6`,5,{c:'#e6dcc6',taper:0})}});S(g,`M${x-58},${-h+22} L${x+56},${-h+14} L${x+60},${-h-16} L${x-54},${-h-12} Z`,...MINE.wood,{lw:5.4,sh:[-5,-9],ang:0});rivets(g,[[x-36,-h+4],[x+40,-h]],4)}
 }else{S(g,`M${w*.42},2 L${w*.44},${-h+10} L${w*.58},${-h+10} L${w*.6},2 Z`,...MINE.wood,{lw:5.4,sh:[-10,-3]})}};
block('mine_wall',{size:[11.2,2.2,2.2],over:.28,seed:2300,side:face,end:face,top:(g,w,d)=>{g.fillStyle='#c2b7d0';g.fillRect(0,0,w,d);for(let i=0;i<30;i++)dry(g,rr(0,w),rr(0,d),rr(70,170),rr(-.2,.2),rr(20,40),R()<.5?'#d6cbe0':'#a094ba',.35);for(let i=0;i<9;i++){const x=rr(60,w-60),y=rr(50,d-60);line(g,`M${x},${y} l${rr(20,60)},${rr(-20,20)} l${rr(10,40)},${rr(-20,30)}`,4.4,{c:'#8378a4'})}for(const[x,y,r,k]of[[210,110,46,0],[700,230,36,2],[1290,120,52,1],[1610,240,34,0]])rock(g,x,y,r,k,...MRL);shard(g,960,220,80,20,.3);shard(g,990,226,54,15,.8)}})}
