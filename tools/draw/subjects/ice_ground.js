// Frosthafen: trodden snow, ways of frosted planks, small drifts
seed=5151;tile('ice',1024,(g,n)=>{paintGround(g,n,'#dfebf3',['#eef6fa','#cfdfec','#d6e5f0','#f4f9fc'],{al:.3});pebbles(g,n,4,['#c2d4e6','#b8cce2'])});
seed=662;tile('ice_way',1024,(g,n)=>{g.fillStyle='#c3d4e6';g.fillRect(0,0,n,n);paintGround(g,n,'#c3d4e6',['#d3e1ee','#b4c8de','#cddcea'],{al:.3});
 // seams of planks run across the whole tile
 for(let k=0;k<8;k++){const y=k*128+20,s0=seed;g.strokeStyle='#a5bad4';g.lineWidth=3.4;g.beginPath();for(let x=0;x<=n;x+=16)g.lineTo(x,y+Math.sin(x/n*TAU*2+k)*3);g.stroke();const x=(k*377)%n;g.beginPath();g.moveTo(x,y);g.lineTo(x+4,y+128);g.stroke();g.fillStyle='#9fb4d0';for(const d of[-12,16])for(const e of[16,112]){g.beginPath();g.arc(x+d,y+e,3,0,7);g.fill()}}
 spread(g,n,9,110,h=>{h.fillStyle='#e8f1f7';trace(h,wob(sample(fhBlob([[-70,6],[-30,-16],[20,-12],[74,2],[30,14],[-26,16]])),3));h.fill()})});
cover('ice',{seed:1510,items:[
 {w:220,h:100,foot:[110,80],count:3,group:2,versions:3,draw:(g,v)=>{fhSoft(g,fhBlob([[-84,4],[-58,-20-v*4],[-20,-36],[22,-30-v*5],[60,-22],[90,4],[40,12],[-40,12]]),'#fbfdff','#bcd2ea','#a8c0de',{lw:4,sh:[-8,-12]})}},
 {w:170,h:110,foot:[85,96],count:5,group:3,versions:3,draw:g=>tuft(g,0,0,1.6,'#8fa9c8')},
 {w:330,h:90,foot:[165,45],count:1,flat:true,versions:2,draw:(g,v)=>{S(g,'M-150,-12 L-20,-18 L140,-10 L130,2 L148,12 L128,20 L-40,16 L-144,22 L-138,4 Z','#b4b9cc','#8c93b6',{lw:0,ang:0});line(g,'M-130,4 C-40,-4 40,8 120,2',2.6,{c:'#8088ac'});S(g,fhBlob(v?[[-120,-16],[-70,-24],[-30,-12],[-60,4],[-110,2]]:[[20,-18],[80,-22],[120,-8],[80,8],[30,4]]),'#f4f9fc',null,{lw:0})}},
 {w:260,h:190,foot:[130,95],count:2,flat:true,versions:2,draw:(g,v)=>{g.globalAlpha=.9;for(const d of v?['M-110,-20 L-50,-4 L-20,-30 L40,-10 L110,-34','M-50,-4 L-30,40 L-44,70','M40,-10 L64,34']:['M-100,30 L-40,10 L10,26 L60,-4 L112,6','M-40,10 L-56,-40','M10,26 L24,66'])line(g,d,5,{c:'#a9c3e0'})}},
 {w:150,h:110,foot:[75,92],count:1,versions:2,draw:(g,v)=>{for(const[x,h,k]of[[-22,34,12],[6,54,15],[30,28,11]])fhSoft(g,`M${x-k},4 L${x-k*.5},${-h*.7} L${x+2},${-h} L${x+k*.7},${-h*.5} L${x+k},4 Z`,'#d6ecf7','#9dc0e2','#8fb0d6',{lw:3.4,sh:[-7,-4]})}}]});
