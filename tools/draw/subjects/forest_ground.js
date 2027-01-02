// Wrackwald: moss and a sandy way with old planks
seed=4242;tile('forest',1024,(g,n)=>{paintGround(g,n,'#a6cfa9',['#bcdcb4','#8dbb9d','#9bc6a2','#b6d6a8']);pebbles(g,n,7,['#8f9fae','#7b86a2'])});
seed=991;tile('forest_way',1024,(g,n)=>{paintGround(g,n,'#dccfa9',['#efe2c0','#bfab98','#e6d8b2','#cdbd9c'],{al:.32});pebbles(g,n,9,['#a99a92','#c0b0a0'])});
// broad blades in one piece, readable on a phone
const fgTuft=(g,v)=>{for(let i=0;i<5;i++){const a=(i-2)*.34+rr(-.1,.1),l=rr(44,70)*(1-Math.abs(i-2)*.14),x=(i-2)*13;foAt(g,x,0,a,h=>S(h,`M-8,3 C-9,${-l*.5} -3,${-l*.8} 4,${-l} C8,${-l*.7} 10,${-l*.4} 9,3 Z`,v==2?'#a8d3a0':'#8ac39c','#5f9a80',{lw:0,sh:[-3,-2]}))}};
cover('forest',{items:[
 {w:190,h:110,foot:[95,96],count:9,group:2,versions:3,draw:fgTuft},
 {w:110,h:80,foot:[55,40],count:5,group:3,flat:true,versions:3,draw:(g,v)=>{for(let j=0;j<3;j++){const a=[-28,26,2][j]+rr(-6,6),b=[-8,-14,20][j]+rr(-4,4);g.fillStyle=['#f4e9c8','#e0c0da','#f4e9c8'][v];for(let q=0;q<5;q++){g.beginPath();g.ellipse(a+Math.cos(q*1.26+v)*8,b+Math.sin(q*1.26+v)*8,7,5,q*1.26+v,0,7);g.fill()}g.fillStyle='#b08a5a';g.beginPath();g.arc(a,b,4,0,7);g.fill()}}},
 {w:130,h:110,foot:[55,95],count:1,group:1,versions:2,draw:(g,v)=>{for(const[x,y,s]of v?[[0,0,1]]:[[0,0,.9],[34,4,.6]])at(g,x,y,s,h=>{S(h,'M-9,2 C-6,-18 -8,-30 -10,-40 L12,-40 C8,-24 8,-10 12,3 Z','#efe3c4','#b3a0ae',{lw:0});S(h,'M-34,-36 C-34,-66 -8,-78 8,-72 C30,-68 42,-50 36,-34 C14,-28 -14,-28 -34,-36 Z','#cf9dbb','#93689b',{lw:0,sh:[-8,-9]})})}},
 // low cut mast stump, no obstacle
 {w:150,h:110,foot:[75,86],count:1,group:1,versions:2,draw:(g,v)=>{S(g,'M-46,8 C-54,-4 -40,-16 -38,-40 L36,-42 C40,-16 56,-6 48,8 C30,2 20,14 2,10 C-14,14 -30,4 -46,8 Z','#a98a78','#775a70',{lw:0,sh:[-10,-6]});S(g,'M-40,-40 C-34,-58 32,-60 38,-42 C32,-26 -32,-24 -40,-40 Z','#dcc59f','#b89a88',{lw:0,sh:[-4,-4]});line(g,'M-20,-42 C-14,-50 14,-50 18,-43 C12,-36 -12,-35 -18,-40',2.6,{c:'#9a7c70'});if(v)S(g,'M20,-50 C36,-56 46,-40 42,-22 C34,-30 30,-20 24,-30 Z','#8cc3a0','#5d9a8a',{lw:0})}},
 {w:330,h:80,foot:[165,40],count:1,flat:true,versions:2,draw:(g,v)=>{S(g,'M-150,-12 L-20,-18 L140,-10 L130,2 L148,12 L128,20 L-40,16 L-144,22 L-138,4 Z','#b7a78f','#948a8c',{lw:0,ang:0});line(g,'M-130,4 C-40,-4 40,8 120,2',2.4,{c:'#8d7d84'});g.fillStyle='#7c6c78';for(const x of[-120,112]){g.beginPath();g.arc(x,-4,4,0,7);g.fill()}}}]});
