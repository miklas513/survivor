// Helper of the Laternenrufer: a small broken ladle robot with a soul light inside.
{const M='#9aa1b8',Ms='#565d84',A='#8a6a72',As='#4c3858',S1='#b9ffe0',S2='#54c9ad',W='#a78463',Ws='#67495a';
function servant(g,P){const a=P.a,leg=(x,l,w)=>grp(g,x,-52,l[0],l[1],l[2],()=>w?(S(g,`M${x-9},-60 L${x+9},-60 L${x+6},6 L${x-6},6 Z`,W,Ws,{lw:4.6}),line(g,`M${x-7},-22 L${x+7},-26`,5,{c:PAPER,taper:0})):(S(g,`M${x-8},-60 L${x+8},-60 L${x+7},-12 L${x-7},-12 Z`,M,Ms,{lw:4.6}),S(g,`M${x-16},-16 C${x-6},-24 ${x+22},-20 ${x+30},6 L${x-16},6 Z`,A,As,{lw:5,sh:[-4,-5]})));
 leg(-26,P.l1,1);leg(22,P.l2,0);
 grp(g,0,-56,a*3,P.by,a*.09,()=>{
  grp(g,54,-112,0,0,P.arm,()=>{line(g,'M52,-112 C76,-104 88,-116 96,-134',15,{taper:0,heavy:0});line(g,'M52,-112 C76,-104 88,-116 96,-134',8,{c:M,taper:0,heavy:0});S(g,'M88,-134 L98,-136 L128,-214 L116,-220 Z',M,Ms,{lw:4.6,sh:[-3,0]});S(g,'M96,-226 C96,-262 156,-270 164,-236 L152,-230 L156,-218 L142,-222 L138,-206 C118,-202 98,-208 96,-226 Z',M,Ms,{lw:5.6,sh:[-7,-7]});line(g,'M104,-230 C118,-222 134,-224 150,-234',3.2)});
  S(g,'M-62,-60 C-82,-96 -80,-142 -62,-172 L64,-176 C84,-140 84,-96 62,-58 C34,-44 -32,-44 -62,-60 Z',M,Ms,{lw:6.4,sh:[-18,-11],in(h){for(const[x,y,l]of[[-52,-76,20],[34,-72,16],[50,-150,24]]){h.globalAlpha=.6;line(h,`M${x},${y} l2,${l}`,7,{c:'#c07a52'});h.globalAlpha=1}}});
  S(g,'M-34,-118 C-36,-150 24,-158 32,-124 L22,-112 L34,-98 C22,-76 -6,-82 -12,-92 L-22,-82 L-26,-100 Z',S1,S2,{lw:5,sh:[-6,-7]});for(const x of[-12,14]){S(g,`M${x-6},-120 C${x-6},-134 ${x+7},-134 ${x+7},-119 C${x+6},-108 ${x-6},-108 ${x-6},-120 Z`,'#1f4058',null,{lw:2})}line(g,'M-6,-98 C0,-94 8,-94 14,-99',3.4,{c:'#1f4058'});
  line(g,'M32,-124 L50,-136 L46,-146',3.2);line(g,'M-34,-118 L-50,-112',3.2);
  line(g,'M-68,-122 C-88,-118 -92,-104 -90,-92',13,{taper:0,heavy:0});line(g,'M-68,-122 C-88,-118 -92,-104 -90,-94',7,{c:M,taper:0,heavy:0});line(g,'M-90,-90 L-96,-78',3);line(g,'M-90,-90 L-84,-76',3);
  grp(g,-60,-176,0,0,P.lid,()=>{S(g,'M-76,-172 C-60,-206 54,-212 78,-178 L74,-166 L-74,-162 Z',A,As,{lw:6,sh:[-10,-9]});S(g,'M-12,-204 C-16,-226 16,-228 14,-205 Z',A,As,{lw:5});line(g,'M36,-200 L44,-184 L36,-178',3.2)})})}
const F=[];for(let i=0;i<4;i++){const s=Math.sin(i/4*TAU);F.push({a:s*.2,by:s*2,l1:[0,0,0],l2:[0,0,0],arm:s*.05,lid:-.03})}
for(let i=0;i<8;i++){const t=i/8*TAU,a=Math.sin(t);F.push({a,by:-Math.abs(a)*9,l1:[a*9,-Math.max(0,a)*24,a*.3],l2:[a*9,-Math.max(0,-a)*24,a*.3],arm:Math.cos(t)*.22,lid:-.04-Math.abs(Math.cos(t))*.12})}
creature('bone_servant',{w:400,h:380,foot:[170,330],upm:195,ppm:72,frames:12,seed:791,lw:1.5,clips:PET_CLIPS,shadow:[.95,.5],draw:(g,i)=>servant(g,F[i])})}
