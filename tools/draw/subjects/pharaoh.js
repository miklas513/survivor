// Der Sandkaiser: golden robot king, a satellite dish is his crown.
{const gold=['#d9a548','#945c55'],goldF=['#a67a58','#6a4560'],blue=['#4a66a8','#303a76'],cr='#eadbb4';
// pose: feet, body, hands, staff angle, dish turn, magic 0..1, burst
const pose=i=>{if(i<8){const P=mdStep(i,8,112,26,30);return{n:P.near,f:P.far,y:P.bob*1.6,r:P.s*.035+.02,hn:[112+P.s*16,-214-P.s*6],hf:[120-P.s*18,-286],st:.06+P.s*.05,d:P.s*.05,w:P.s}}
 const B={8:{n:[-60,0,0],f:[54,0,0],y:6,r:-.06,hn:[24,-330],hf:[120,-250],st:-.45,d:-.1,w:-.4},9:{n:[-76,0,0],f:[62,0,0],y:12,r:-.17,hn:[-34,-420],hf:[134,-330],st:-1.02,d:-.22,w:-1},10:{n:[-88,0,.3],f:[96,0,0],y:30,r:.24,hn:[128,-112],hf:[96,-210],st:1.98,d:.25,w:1,hit:1},11:{n:[-70,0,0],f:[74,0,0],y:16,r:.12,hn:[146,-176],hf:[110,-240],st:.7,d:.1,w:.4},
 12:{n:[-70,0,0],f:[60,0,0],y:26,r:.06,hn:[60,-220],hf:[130,-230],st:1.2,d:0,w:-.3},13:{n:[-112,0,.25],f:[66,0,0],y:58,r:.2,hn:[10,-210],hf:[150,-196],st:1.46,d:.1,w:-.8},14:{n:[-150,-14,.9],f:[128,0,0],y:40,r:.36,hn:[176,-216],hf:[112,-250],st:1.52,d:.26,w:1.4,rush:1},15:{n:[-84,0,.1],f:[84,0,0],y:24,r:.16,hn:[130,-210],hf:[120,-250],st:1,d:.1,w:.5},
 16:{n:[-54,0,0],f:[52,0,0],y:4,r:-.03,hn:[96,-300],hf:[136,-310],st:.02,d:-.12,w:.2,m:.3},17:{n:[-58,0,0],f:[56,0,0],y:-4,r:-.1,hn:[92,-346],hf:[150,-420],st:-.06,d:-.5,w:-.5,m:1},18:{n:[-66,0,0],f:[70,0,0],y:14,r:.1,hn:[150,-250],hf:[186,-320],st:.3,d:.3,w:.9,m:1,wave:1},19:{n:[-56,0,0],f:[58,0,0],y:6,r:.03,hn:[116,-230],hf:[140,-280],st:.12,d:.08,w:.3,m:.25}};return B[i]};
creature('pharaoh',{w:1000,h:800,foot:[430,700],upm:120,frames:20,clips:{walk:[0,8],blow:[8,4],charge:[12,4],cast:[16,4]},seed:871,lw:1.35,shadow:[3,1.3],draw:(g,i)=>{const P=pose(i),H=[0,-152+P.y],up=p=>{const[x,y]=rot(p[0]-H[0],p[1]+152,P.r);return[x+H[0],y+H[1]]};
 const shoe=mdShoe(96,42,blue),band=k=>h=>{shoe(h);line(h,'M-36,-22 L40,-26',7,{c:'#d9a548',taper:0})};
 const cape=()=>{const w=P.w*26,a=up([-62,-342]),b=up([-20,-330]);mdPiece(g,[[a[0],a[1],1],[b[0],b[1],1],[-50,-150+P.y],[-74-w*.3,-44,1],[-98-w*.5,-62],[-118-w*.8,-34,1],[-136-w*.9,-66],[-164-w,-52,1],[-132-w*.5,-180],[-100,-280]],MD.red,{lw:6,sh:[-10,-20],in(h){for(const x of[-70,-100,-128])line(h,`M${x*.7},-320 Q${x-10},-190 ${x-20-w*.6},-50`,4,{c:'#70305a'})}})};
 cape();
 mdLeg(g,[26,-150+P.y],[P.f[0]+10,P.f[1]-14,P.f[2]*.5],{l:78,c:goldF,w:[30,26,20],knob:24,shoe:mdShoe(88,40,['#3a4a86','#282f63'])});
 // far arm
 const sf=up([62,-322]),hf=P.hf,jf=joint(sf,hf,84,1);limb(g,sf,jf,hf,[24,22,18],...goldF,{lw:5.5});S(g,mdOval(jf[0],jf[1],20,19),MD.steel[0],MD.steel[1],{lw:5});
 g.save();g.translate(hf[0],hf[1]);g.rotate(Math.atan2(hf[1]-jf[1],hf[0]-jf[0]));mdPiece(g,[[-16,-18],[14,-20],[22,0],[14,20],[-16,18]],blue,{lw:5});for(const k of[-1,0,1])mdTube(g,[[16,k*12],[40,k*17],[54,k*(P.m?22:9)]],11,MD.brass,{ink:5});g.restore();
 if(P.m)for(let k=0;k<3;k++){const r=(18+k*17)*P.m;g.globalAlpha=.9-k*.22;line(g,mdOval(hf[0]+44,hf[1]-8,r,r*.8,k+i).replace(' Z',''),7,{c:k%2?'#d9b4ff':'#9a5be0'});g.globalAlpha=1}
 mdLeg(g,[-34,-150+P.y],[P.n[0]-10,P.n[1],P.n[2]*.5],{l:80,c:gold,w:[33,29,23],knob:27,shoe:band()});
 g.save();g.translate(H[0],H[1]);g.rotate(P.r);g.translate(0,152);
 // dish: the crown, behind the head
 g.save();g.translate(0,-432);g.rotate(.2+P.d);mdTube(g,[[0,30],[0,-30]],16,MD.steel,{ink:6});
 S(g,'M-142,-62 C-120,18 112,20 140,-66 C96,-20 -92,-16 -142,-62 Z',...gold,{lw:7,sh:[-8,-16]});S(g,'M-142,-62 C-104,-116 96,-120 140,-66 C92,-14 -96,-12 -142,-62 Z',cr,'#b29fae',{lw:6.5,sh:[-14,-14],in(h){for(const k of[.35,.68])line(h,mdOval(0,-64,142*k,48*k).replace(' Z',''),3.6,{c:'#8d7596'});for(const x of[-90,-44,8,60,104])line(h,`M0,-62 L${x*1.5},${-64+(Math.abs(x)<60?-60:-30)}`,3,{c:'#8d7596'});if(P.m){h.globalAlpha=.75*P.m;h.fillStyle='#a566ea';h.beginPath();h.ellipse(0,-64,80,28,0,0,7);h.fill();h.globalAlpha=1}}});
 // one bite is missing, patched with a plate
 mdPiece(g,[[78,-98,1],[118,-92,1],[110,-62,1],[72,-70,1]],MD.steel,{lw:4.6,sh:[-5,-5]});mdBolt(g,86,-88,3,INK);mdBolt(g,104,-74,3,INK);
 for(const x of[-74,0,70])mdTube(g,[[x,-62],[x*.5+4,-106],[4,-142]],6,MD.steel,{ink:4.5});mdPiece(g,mdOval(4,-146,15+(P.m||0)*9,14+(P.m||0)*9),P.m?['#c48cfa','#7a3fc4']:MD.red,{lw:5});g.restore();
 // body
 mdPiece(g,[[-72,-196],[-98,-270],[-104,-338],[-60,-364],[62,-366],[104,-338],[92,-268],[64,-196],[0,-182]],gold,{lw:7.5,sh:[-26,-16],in(h){dry(h,-60,-300,80,-1.4,30,'#f3d595',.6);line(h,'M-96,-252 Q0,-232 96,-254',5,{taper:0});line(h,'M-84,-226 Q0,-206 84,-228',5,{taper:0})}});
 // window with a tape machine behind it
 mdPiece(g,[[-22,-296,1],[58,-302,1],[56,-254,1],[-20,-248,1]],['#2b2350','#2b2350'],{lw:5.5});for(const x of[2,36]){S(g,mdOval(x,-275,13,13),...MD.cream,{lw:3.6,sh:[-3,-3]});const q=i*.8;line(g,`M${x-Math.cos(q)*9},${-275-Math.sin(q)*9} L${x+Math.cos(q)*9},${-275+Math.sin(q)*9}`,3.4,{taper:0})}
 for(const[x,y]of[[-76,-322],[-78,-282],[84,-320]])mdBolt(g,x,y,4.4);line(g,'M70,-238 L84,-262 L78,-274',4);
 // skirt of plates
 for(const[x,w,c]of[[-62,44,blue],[62,42,blue],[-30,42,[cr,'#a99aae']],[32,42,[cr,'#a99aae']],[0,48,blue]])mdPiece(g,[[x-w*.5,-202,1],[x+w*.5,-202,1],[x+w*.62+P.w*4,-118,1],[x+P.w*5,-100,1],[x-w*.62+P.w*4,-120,1]],c,{lw:5.5,sh:[-7,-9]});
 mdPiece(g,[[-80,-212,1],[78,-214,1],[76,-188,1],[-78,-186,1]],MD.brass,{lw:5.5});mdPiece(g,mdOval(4,-200,20,18),MD.red,{lw:5});
 // collar of keys
 mdPiece(g,[[-94,-344],[-40,-370],[50,-372],[96,-346],[60,-318],[0,-306],[-60,-316]],blue,{lw:6,in(h){for(let k=-4;k<5;k++)line(h,`M${k*16+2},-380 L${k*24},-300`,7,{c:cr,taper:0,heavy:0})}});
 // head
 g.save();g.translate(8,-372);g.rotate(-P.r*.6);
 mdPiece(g,[[-66,42,1],[-82,-10],[-62,-78],[-10,-102],[46,-92],[74,-46],[78,36,1],[44,26],[-30,26]],blue,{lw:7,sh:[-14,-14],in(h){for(let k=0;k<7;k++){const y=-84+k*22;line(h,`M-96,${y+26} Q-50,${y-2} -26,${y-4}`,8.5,{c:cr,taper:0,heavy:0});line(h,`M92,${y+22} Q72,${y} 50,${y-4}`,8.5,{c:cr,taper:0,heavy:0})}}});
 mdPiece(g,[[-34,10],[-42,-34],[-30,-68],[10,-76],[50,-68],[62,-34],[52,8],[32,26],[-10,26]],gold,{lw:6,sh:[-11,-13]});
 mdPiece(g,[[-40,-62,1],[10,-72],[58,-64,1],[58,-50,1],[10,-58],[-40,-46,1]],MD.red,{lw:4.6,sh:[-3,-4]});
 const ec=P.m?'#b46cff':'#ff5a2e',eh=P.m?'#f0dcff':'#ffe2b0';for(const[x,y]of[[-10,-30],[36,-32]]){mdPiece(g,[[x-18,y+1,1],[x-4,y-11],[x+14,y-8],[x+20,y+3,1],[x,y+9]],['#2b2350','#2b2350'],{lw:4.5});mdEye(g,x+2,y-1,7.5,ec,eh)}
 line(g,'M-34,-42 L8,-36',7,{taper:0});line(g,'M24,-37 L56,-46',7,{taper:0});line(g,'M12,-26 L18,-10 L10,-8',4);
 mdPiece(g,[[-12,4,1],[38,2,1],[34,16+(P.hit||P.wave?10:0),1],[-8,17+(P.hit||P.wave?10:0),1]],['#2b2350','#2b2350'],{lw:4.5});for(const x of[0,13,26])mdPiece(g,[[x-4,4,1],[x+5,4,1],[x+4,11,1],[x-3,11,1]],MD.cream,{lw:2.4,sh:[0,0]});
 // beard: a plug on a cable
 mdTube(g,[[14,24],[18,46],[14+P.w*8,64]],13,blue,{ink:5,rings:8});grp(g,0,0,14+P.w*8,66,0,()=>{mdPiece(g,[[-13,-4,1],[13,-4,1],[10,18,1],[-10,18,1]],MD.brass,{lw:4.6});line(g,'M-5,20 L-5,32',5,{c:'#dfe4ee',taper:0});line(g,'M6,20 L6,32',5,{c:'#dfe4ee',taper:0})});
 g.restore();g.restore();
 // near arm with the staff
 const sn=up([-58,-318]),hn=P.hn,jn=joint(sn,hn,92,1);
 const staff=()=>{g.save();g.translate(hn[0],hn[1]);g.rotate(P.st);mdTube(g,[[0,210],[0,-190]],15,MD.brass,{ink:6.5,rings:44,rw:4});mdPiece(g,[[-9,208,1],[9,208,1],[1,236,1]],MD.steel,{lw:5});for(const[y,w]of[[-110,58],[-138,44],[-166,30]])mdTube(g,[[-w,y],[w,y-4]],8,MD.steel,{ink:5});mdPiece(g,mdOval(0,-200,19,18),MD.red,{lw:5.5});if(P.m)mdPiece(g,mdOval(0,-201,19+7*P.m,18+7*P.m),['#c48cfa','#7a3fc4'],{lw:5});g.restore()};
 staff();limb(g,sn,jn,hn,[30,27,21],...gold,{lw:6});S(g,mdOval(jn[0],jn[1],25,24),MD.steel[0],MD.steel[1],{lw:5.5});mdBolt(g,jn[0],jn[1],5);
 mdPiece(g,[[sn[0]-46,sn[1]+18],[sn[0]-44,sn[1]-26],[sn[0]-4,sn[1]-46],[sn[0]+36,sn[1]-24],[sn[0]+40,sn[1]+16],[sn[0]-2,sn[1]+28]],blue,{lw:6.5,sh:[-10,-12],in(h){line(h,`M${sn[0]-60},${sn[1]+6} Q${sn[0]},${sn[1]+22} ${sn[0]+60},${sn[1]+2}`,8,{c:'#d9a548',taper:0,heavy:0})}});
 mdPiece(g,mdOval(hn[0],hn[1],27,25),blue,{lw:6});for(const k of[-1,0,1])line(g,`M${hn[0]+4},${hn[1]+k*11} L${hn[0]+22},${hn[1]+k*11+2}`,4,{taper:0});
 if(P.hit){const x=hn[0]+Math.sin(P.st)*205,y=Math.min(-4,hn[1]-Math.cos(P.st)*205);for(let k=0;k<7;k++){const a=-2.9+k*.45;line(g,`M${x+Math.cos(a)*34},${y+Math.sin(a)*26} L${x+Math.cos(a)*(78+k%2*26)},${y+Math.sin(a)*(66+k%2*24)}`,11,{c:k%2?'#f5e6bd':INK})}}
 if(P.rush)for(const[y,l]of[[-300,120],[-240,170],[-170,140],[-90,150]])line(g,`M${-120-l},${y} L-130,${y+4}`,8,{c:'#f5e6bd'});
}})}
