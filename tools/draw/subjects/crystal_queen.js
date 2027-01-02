// Die Kristallkönigin: a chandelier that learned to walk. 0-7 walk, 8-11 blow, 12-15 charge, 16-19 cast
{const B=MINE.brass,G=MINE.gem,G2=['#ffb9de','#b85fa8'];
const flame=(g,x,y,s,k)=>{g.save();g.translate(x,y);g.scale(s,s);const q=k%3*3-3;trace(g,wob(sample(`M-13,0 C-20,-20 ${-6+q},-26 ${q*1.6},-54 C${8+q},-34 20,-22 13,0 C8,10 -8,10 -13,0 Z`),1.4));g.fillStyle='#c76bf0';g.fill();ink(g,sample(`M-13,0 C-20,-20 ${-6+q},-26 ${q*1.6},-54 C${8+q},-34 20,-22 13,0 C8,10 -8,10 -13,0 Z`),3.4/s);g.fillStyle='#ffe6fb';g.beginPath();g.ellipse(0,-10,6,11,0,0,7);g.fill();g.restore()};
const candle=(g,x,y,s,k,f=1)=>{S(g,`M${x-24*s},${y-6*s} C${x-14*s},${y+12*s} ${x+14*s},${y+12*s} ${x+24*s},${y-6*s} Z`,...B,{lw:5,sh:[-5,-5]});S(g,`M${x-9*s},${y-4*s} L${x-10*s},${y-40*s} L${x+9*s},${y-38*s} L${x+9*s},${y-4*s} Z`,...MINE.cream,{lw:4.4,sh:[-5,-3]});flame(g,x,y-44*s,s*f,k)};
const drop=(g,x,y,s,c=G,a=0)=>{g.save();g.translate(x,y);g.rotate(a);g.scale(s,s);S(g,'M0,-4 L11,12 L9,30 L0,44 L-10,29 L-11,11 Z',c[0],c[1],{lw:4/s,sh:[-7,-7]});g.fillStyle='#fff0f8';g.beginPath();g.ellipse(-4,14,2.4,6,.3,0,7);g.fill();g.restore()};
// brass arm with a fist of three crystal claws; a1 shoulder, a2 elbow
const arm=(g,x,y,a1,a2,k,side)=>{const e=rot(112,0,a1),h=rot(118,0,a1+a2),ex=x+e[0],ey=y+e[1],hx=ex+h[0],hy=ey+h[1];pipe(g,`M${x},${y} Q${(x+ex)/2},${(y+ey)/2-16} ${ex},${ey}`,20,...B);drop(g,(x+ex)/2,(y+ey)/2+12,.7,G2);pipe(g,`M${ex},${ey} Q${(hx+ex)/2+h[1]*.12*side},${(hy+ey)/2-h[0]*.12*side} ${hx},${hy}`,17,...B);S(g,`M${ex-17},${ey} a17,17 0 1,1 34,1 a17,17 0 1,1 -34,-1 Z`,...B,{lw:5,sh:[-5,-5]});for(const q of[-.5,0,.5])shard(g,hx,hy,q?62:80,12,a1+a2+Math.PI/2+q,q?G2:G,5);S(g,`M${hx-19},${hy} a19,18 0 1,1 38,1 a19,18 0 1,1 -38,-1 Z`,...B,{lw:5,sh:[-6,-6]})};
const pose=i=>{const t=turn(i%8),a=Math.sin(t);const W={rot:a*.05,bx:a*7,by:-Math.abs(a)*9,aR:[.25+a*.12,-.9],aL:[2.9+a*.12,.9],t,f:1,lean:0,spread:0,drop:0};if(i<8)return W;
 const K=[{rot:-.1,by:6,aR:[-.7,-.8],aL:[3.5,1],f:1.15},{rot:-.2,by:14,bx:-26,aR:[-1.5,-.5],aL:[3.9,1],f:1.4},{rot:.24,by:22,bx:40,aR:[.5,.25],aL:[2.5,-.4],f:.9,spread:14},{rot:.1,by:8,bx:16,aR:[.7,-.2],aL:[2.7,.5],f:1},
 {rot:-.08,by:16,aR:[.9,1.2],aL:[2.3,-1.2],f:1.1,spread:8},{rot:-.16,by:46,bx:-34,aR:[1,1.6],aL:[2.2,-1.5],f:1.4,spread:30},{rot:.42,by:20,bx:56,aR:[-.15,-.1],aL:[2.6,1.1],f:.8,spread:-10},{rot:.2,by:8,bx:20,aR:[.1,-.5],aL:[2.8,.8],f:1},
 {rot:0,by:10,aR:[.6,-1.6],aL:[2.54,1.6],f:.8},{rot:0,by:28,aR:[1,-2.3],aL:[2.14,2.3],f:.55,spread:10},{rot:0,by:-18,aR:[-.6,-.3],aL:[3.74,.3],f:1.9,spread:16},{rot:0,by:0,aR:[-.1,-.5],aL:[3.24,.5],f:1.3}][i-8];return{...W,rot:0,bx:0,...K,t:i%2}};
creature('crystal_queen',{w:1060,h:900,foot:[480,780],upm:139,frames:20,clips:{walk:[0,8],blow:[8,4],charge:[12,4],cast:[16,4]},seed:551,lw:1.4,shadow:[2.9,1.3],draw:(g,i)=>{const P=pose(i),w=i<8;
 const leg=(x,p,back)=>{const a=w?Math.sin(P.t+p):0,c=w?Math.cos(P.t+p):0,fx=x*1.35+c*16+Math.sign(x)*P.spread,fy=-Math.max(0,a)*34+(back?-20:6);pipe(g,`M${x*.5+P.bx*.5},-170 C${x*1.5},-170 ${x*1.7},-90 ${x*1.16+c*8},-62 S${fx-Math.sign(x)*14},${fy-30} ${fx},${fy-16}`,back?17:21,...B);S(g,`M${fx-17},${fy-20} C${fx-10},${fy-34} ${fx+12},${fy-34} ${fx+18},${fy-20} L${fx+Math.sign(x)*12},${fy+6} Z`,...B,{lw:5,sh:[-5,-6]})};
 leg(-84,Math.PI,1);leg(88,0,1);
 g.save();g.translate(P.bx,P.by);g.translate(0,-160);g.rotate(P.rot);g.translate(0,160);
 // back row of candles
 for(const[x,y,k]of[[-118,-452,1],[118,-452,2]]){pipe(g,`M${x*.2},-372 C${x*.7},-356 ${x*1.05},-390 ${x},${y+6}`,13,...B);candle(g,x,y,.95,i+k,P.f)}
 arm(g,-78,-378,P.aL[0],P.aL[1],i,-1);
 // gown of crystal tiers
 S(g,'M-54,-352 C-70,-290 -118,-220 -152,-136 C-80,-104 80,-104 154,-138 C118,-222 72,-290 56,-352 Z','#8d3f92','#5e2a78',{lw:8,sh:[-30,-10]});
 for(const[y,n,r,s]of[[-176,8,136,1.5],[-232,7,104,1.35],[-284,5,72,1.2],[-330,4,46,1]])for(let k=0;k<n;k++){const u=(k/(n-1)-.5)*2;drop(g,u*r,y+(1-u*u)*12,s,(k+n)%2?G:G2,-u*.28+(w?Math.sin(P.t+k)*.05:P.rot*.5))}
 for(const[y,r]of[[-178,146],[-236,112],[-288,80]])pipe(g,`M${-r},${y-6} Q0,${y+22} ${r},${y-6}`,10,...B,{ol:6});
 // waist, chest, collar ring
 S(g,'M-44,-366 C-60,-340 -46,-322 0,-320 C48,-322 62,-342 46,-366 Z',...B,{lw:6,sh:[-10,-8]});
 S(g,'M-58,-404 C-48,-360 50,-360 60,-404 C40,-420 -40,-420 -58,-404 Z',...G,{lw:6,sh:[-14,-12]});line(g,'M-30,-400 L0,-370 L32,-402',4);
 S(g,'M-104,-412 C-60,-438 60,-438 106,-412 C112,-392 60,-378 0,-378 C-62,-378 -112,-390 -104,-412 Z',...B,{lw:6.5,sh:[-10,-10],in(h){line(h,'M-96,-406 C-40,-424 40,-424 96,-406',5,{c:'#f3cf94'})}});
 for(const x of[-84,-44,2,46,86])drop(g,x,-388+(1-Math.abs(x)/90)*10,.95,x%4?G:G2);
 arm(g,80,-380,P.aR[0],P.aR[1],i,1);
 // head: cut crystal with a mask
 pipe(g,'M0,-414 L0,-440',26,...B,{cap:'butt'});
 S(g,'M-50,-452 L-62,-500 L-40,-548 L10,-562 L52,-544 L66,-500 L50,-450 L2,-424 Z',...G,{lw:7,sh:[-18,-14],in(h){line(h,'M-40,-548 L-24,-520 L34,-520 L52,-544',3.4);line(h,'M-24,-520 L-62,-500',3);line(h,'M34,-520 L66,-500',3)}});
 S(g,'M-38,-514 C-10,-526 32,-526 50,-510 C50,-474 36,-444 8,-436 C-20,-446 -38,-474 -38,-514 Z','#f6e6ee','#b99ac8',{lw:5.5,sh:[-10,-9]});
 for(const[d,x]of[['M-26,-494 L2,-484 L-2,-474 C-14,-470 -26,-478 -26,-494 Z',-12],['M42,-496 L16,-484 L20,-474 C32,-470 42,-480 42,-496 Z',28]]){glow(g,'#d23cff',16,()=>{trace(g,wob(sample(d),.8));g.fillStyle='#b02ee0';g.fill()});ink(g,sample(d),3);g.fillStyle='#ffe3ff';g.beginPath();g.arc(x,-482,2.8,0,7);g.fill()}
 line(g,'M-4,-454 C4,-450 14,-450 22,-457',4);line(g,'M34,-512 L28,-500 L36,-494',3);
 // crown: chandelier ring with candles and a torn chain
 pipe(g,'M4,-566 L6,-612',12,...B);S(g,'M-10,-612 a16,15 0 1,1 32,2 a16,15 0 1,1 -32,-2 Z',...B,{lw:5});for(const[x,y,r]of[[14,-640,.3],[2,-662,-.4]])grp(g,x,y,0,0,r+(w?Math.sin(P.t)*.15:P.rot),()=>{g.lineWidth=15;g.strokeStyle=INK;g.beginPath();g.ellipse(x,y,9,14,0,0,7);g.stroke();g.lineWidth=7;g.strokeStyle=B[0];g.stroke()});
 pipe(g,'M-74,-566 C-50,-540 60,-540 82,-566',15,...B);for(const[x,y,s,k]of[[-76,-572,.8,0],[-30,-560,.95,1],[40,-560,.95,2],[84,-572,.8,1]])candle(g,x,y,s,i+k,P.f);
 g.restore();leg(-40,0,0);leg(44,Math.PI,0)}})}
