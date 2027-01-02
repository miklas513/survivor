// Colour-key pictures: red = colour, black = its shade, green = second colour, blue = ink. Shaders of the effects tint them.
// --- explosion: six pictures of 384, radius 184 = reach of the blast
picture('effects/blast',1152,768,g=>{const cell=(i,f)=>{g.save();g.beginPath();g.rect(i%3*384,(i/3|0)*384,384,384);g.clip();g.translate(i%3*384+192,(i/3|0)*384+192);seed=500+i*971;f();g.restore()};
 const puffs=(R,q,n,t,hole,gaps=0)=>{const P=[];for(let k=0;k<n;k++){if(gaps&&k%gaps==gaps-1)continue;const a=k*TAU/n+t+rr(-.1,.1);P.push([Math.cos(a)*(R-q)*rr(.94,1),Math.sin(a)*(R-q)*rr(.94,1),q*rr(.72,1)])}
  const c=cv(384,384),h=c.getContext('2d');h.translate(192,192);const disc=(x,y,r,f)=>{h.fillStyle=f;h.beginPath();h.arc(x,y,r,0,7);h.fill()};
  for(const[x,y,r]of P)disc(x,y,r,KI);if(hole>=0&&hole<8)disc(0,0,R-q,KI);for(const[x,y,r]of P)disc(x,y,r-7,KS);if(hole>=0&&hole<8)disc(0,0,R-q,KS);for(const[x,y,r]of P)disc(x-r*.16,y-r*.2,(r-7)*.78,KL);if(hole>=0&&hole<8)disc(-4,-4,R-q*1.15,KL);
  for(const[x,y,r]of P){const a=Math.atan2(y,x);kLine(h,arcPts(r*.52,a-.5,a+2.1,1,3).map(([u,v])=>[u+x,v+y]),4)}
  if(hole>=8){h.globalCompositeOperation='destination-out';trace(h,wob(arcPts(hole,0,TAU,hole*.1,5),6));h.fill();h.globalCompositeOperation='source-over'}g.drawImage(c,-192,-192)};
 cell(0,()=>{kFill(g,burst(0,0,150,52,8,.2),KL,{lw:9});kFill(g,burst(0,0,104,38,8,.2),KA,{lw:0})});
 cell(1,()=>{puffs(172,60,11,.1,0);kFill(g,burst(0,0,128,62,9,.1),KA,{lw:7})});
 cell(2,()=>{puffs(184,58,12,.3,70);fxStroke2(g,64,8)});
 cell(3,()=>{puffs(184,46,13,.2,118,5)});
 cell(4,()=>{puffs(184,32,14,.5,-1,3)});
 cell(5,()=>{puffs(184,17,13,.8,-1,2)});
 function fxStroke2(g,r,n){for(let k=0;k<n;k++){const a=k*TAU/n+.2;kLine(g,`M${Math.cos(a)*r*.2},${Math.sin(a)*r*.2} L${Math.cos(a)*r*1.5},${Math.sin(a)*r*1.5}`,9,KA)}}
});
// --- crescent of a blow: left = start of the swing, top = outer edge
picture('effects/slash',1024,256,g=>{const T=x=>Math.pow(Math.max(0,Math.sin(Math.PI*Math.min(1,Math.max(0,x/1024)))),.62)*226;g.lineCap='round';
 const ridge=[];for(let x=14;x<=1010;x+=6)ridge.push([x,12]);const low=ridge.map(([x])=>[x,12+T(x)*.66]).reverse();trace(g,wob(ridge.concat(low),2));g.fillStyle=KL;g.fill();
 for(let k=0;k<120;k++){const u=k/119,y0=u*226+10,c=u<.12?KA:u>.58?(R()<.6?KS:KL):(R()<.82?KL:KS);const m=Math.asin(Math.pow(Math.min(1,u),1/.62))/Math.PI;let a=1024*(m+rr(0,.05)),b=1024*(1-m-rr(0,.12)*(1+u*2));if(b-a<20)continue;g.strokeStyle=c;g.lineWidth=rr(2,5);g.beginPath();g.moveTo(Math.max(10,a),y0);g.quadraticCurveTo((a+b)/2,y0+rr(-3,3),Math.min(1014,b),y0+rr(-2,2));g.stroke()}
 g.globalCompositeOperation='destination-out';for(let k=0;k<26;k++){const u=rr(.5,1),x=rr(120,900);g.lineWidth=rr(2,6);g.beginPath();g.moveTo(x,u*226+10);g.lineTo(x+rr(80,300),u*226+10);g.stroke()}g.globalCompositeOperation='source-over';
 kLine(g,'M6,11 L1018,11',13,KI,{a:2});for(const[x,y,l]of[[240,120,330],[420,168,280],[180,64,200],[600,92,240]])kLine(g,`M${x},${y} L${x+l},${y+2}`,5)});
// --- ring of fumes, repeats sideways: top = outer edge
picture('effects/fumes',1024,256,g=>{const wrap=(x,r,f)=>{for(const d of[-1024,0,1024])if(x+d+r>0&&x+d-r<1024){g.save();g.translate(x+d,0);const s=seed,q=s2;f();g.restore();seed=s;s2=q}R()};g.lineCap='round';
 for(let k=0;k<230;k++){const x=rr(0,1024),e=rr(90,246),w=rr(3,8),c=R()<.68?KL:KS,l=rr(-26,-6);wrap(x,40,()=>{g.strokeStyle=c;g.lineWidth=w;g.beginPath();g.moveTo(0,48);g.quadraticCurveTo(l*.3,e*.6,l,e);g.stroke()})}
 const P=[];for(let k=0;k<22;k++){const r=[50,28,42,34,54,26,38][k%7]+rr(-3,3);P.push([k*46.5+rr(-7,7),r+6+(k%3==1?22:0),r])};
 for(const[x,y,r]of P)wrap(x,r+12,()=>{g.fillStyle=KI;g.beginPath();g.arc(0,y,r+3,0,7);g.fill()});for(const[x,y,r]of P)wrap(x,r+12,()=>{g.fillStyle=KS;g.beginPath();g.arc(0,y+2,r-5,0,7);g.fill()});for(const[x,y,r]of P)wrap(x,r+12,()=>{g.fillStyle=KL;g.beginPath();g.arc(-3,y-5,(r-5)*.9,0,7);g.fill()});
 for(const[i,[x,y,r]]of P.entries())wrap(x,r+12,()=>{if(r>36)kLine(g,arcPts(r*.5,-2.6,1.4,1,2).map(([a,b])=>[a,b+y]),6);if(i%2)kLine(g,`M${-r*.3},${y-r*.55} Q0,${y-r*.72} ${r*.4},${y-r*.45}`,7,KA)});
 for(let k=0;k<9;k++){const x=rr(0,1024),y=rr(110,170);wrap(x,40,()=>kLine(g,`M0,${y} q-4,26 -16,${rr(40,62)}`,6,k%3?KI:KA))}});
// --- marks on the ground: nine rings, radius 248 of 256 = the exact edge
picture('effects/rings',1536,1536,g=>{const E=248,cell=(i,f)=>{g.save();g.beginPath();g.rect(i%3*512,(i/3|0)*512,512,512);g.clip();g.translate(i%3*512+256,(i/3|0)*512+256);seed=700+i*331;f();g.restore()};
 const edge=(w,c=KL,o)=>{kBrushRing(g,E-w/2-2,w,c,o)},inkRing=(r,w,o={})=>kLine(g,arcPts(r,-1.9,-1.9+TAU*1.01,2,4),w,KI,{taper:0,heavy:0,...o});
 const tooth=(a,r0,r1,w,c,lw=5)=>{const p=(r,t)=>`${(Math.cos(t)*r).toFixed(1)},${(Math.sin(t)*r).toFixed(1)}`;kFill(g,`M${p(r0,a-w)} L${p(r1,a)} L${p(r0,a+w)} Z`,c,{lw})};
 cell(0,()=>{inkRing(E-3,6);edge(15);for(let k=0;k<32;k++){const a=k*TAU/32;if(k%4)kLine(g,`M${Math.cos(a)*226},${Math.sin(a)*226} L${Math.cos(a)*(k%2?214:206)},${Math.sin(a)*(k%2?214:206)}`,7,KL)}
  for(let k=0;k<8;k++){const a=k*TAU/8-Math.PI/2;tooth(a,k%2?168:150,k%2?206:226,k%2?.1:.15,KL,5);if(!(k%2)){const p=(r,t)=>`${Math.cos(t)*r},${Math.sin(t)*r}`;kFill(g,`M${p(150,a)} L${p(218,a)} L${p(150,a+.13)} Z`,KS,{lw:0})}}kBrushRing(g,146,7,KL,{tail:.3})});
 cell(1,()=>{edge(13,KL,{turn:TAU*.3,from:-1.9});edge(13,KL,{turn:TAU*.3,from:-1.9+TAU/3});edge(13,KL,{turn:TAU*.3,from:-1.9+TAU*2/3});for(let k=0;k<3;k++){const a=-1.9+k*TAU/3-.12;g.save();g.rotate(a);g.translate(232,0);g.rotate(TAU/4);kFill(g,star4(0,0,26,.1),KA,{lw:5});g.restore()}kBrushRing(g,212,5,KL,{tail:.5})});
 cell(2,()=>{edge(12);kBrushRing(g,196,7,KL,{tail:.4,from:.6});for(let k=0;k<12;k++){const a=k*TAU/12+.1;kLine(g,`M${Math.cos(a)*228},${Math.sin(a)*228} L${Math.cos(a)*(k%2?206:212)},${Math.sin(a)*(k%2?206:212)}`,k%2?9:6,k%2?KL:KA)}});
 cell(3,()=>{edge(20,KL,{tail:.3});for(let k=0;k<3;k++){const a=k*TAU/3+.5;kFill(g,arcPts(13,0,TAU,1,3).map(([x,y])=>[x+Math.cos(a)*196,y+Math.sin(a)*196]),KL,{lw:0})}});
 cell(4,()=>{inkRing(E-3,6);edge(13);for(let k=0;k<3;k++)tooth(k*TAU/3-Math.PI/2,214,120,.2,KL,8);for(let k=0;k<12;k++)if(k%4)tooth(k*TAU/12-Math.PI/2,222,200,.05,KL,0)});
 cell(5,()=>{edge(16);kFill(g,star4(0,0,150,0),KL,{lw:0})});
 cell(6,()=>{edge(19);for(let k=0;k<10;k++)tooth(k*TAU/10+.2,228,k%2?178:196,.12,KL,4)});
 cell(7,()=>{inkRing(E-3,6);edge(18);for(let k=0;k<12;k++)tooth(k*TAU/12+.1,224,k%2?158:190,.13,KL,5);kBrushRing(g,146,6,KL,{tail:.5})});
 cell(8,()=>{for(let k=0;k<14;k++){const a=k*TAU/14+rr(-.06,.06),l=rr(44,66);g.save();g.rotate(a);kFill(g,`M176,-34 C206,-40 ${184+l*.5},-6 ${180+l},26 C${190+l*.2},24 190,40 172,34 C164,12 164,-10 176,-34 Z`,KL,{lw:6});kFill(g,`M178,-14 C194,-16 196,4 ${188+l*.35},18 C186,18 180,24 174,18 Z`,KA,{lw:0});g.restore()}kBrushRing(g,172,14,KL)});
});
// --- upright tongues around a place: four flames that follow each other, four thorns. 128 x 256, root at the bottom
picture('effects/tongues',1024,256,g=>{for(let i=0;i<8;i++){g.save();g.beginPath();g.rect(i*128,0,128,256);g.clip();g.translate(i*128+64,250);seed=900+i*77;
 if(i<4){const t=i/4*TAU,a=Math.sin(t)*16,b=Math.cos(t)*12;kFill(g,`M-44,-6 C-60,-60 -46,-104 ${-30+a},-132 C${-26+a},-112 ${-20+a},-106 ${-12+a},-104 C${-18+b},-150 ${4+b},-190 ${10+a},-232 C${26+a},-188 ${44+b},-160 ${32+b},-112 C${38},-112 ${44+a},-122 ${46+a},-140 C58,-96 62,-50 42,-6 C16,4 -16,4 -44,-6 Z`,KL,{lw:8});kFill(g,`M-26,-8 C-36,-44 -20,-72 ${-8+b},-90 C${-2+b},-70 ${6+a},-90 ${8+a},-124 C${30+a},-88 36,-44 24,-8 C8,-2 -10,-2 -26,-8 Z`,KA,{lw:0})}
 else{const s=i%2?-1:1;g.scale(s,1);const h=[226,190,212,176][i-4];kFill(g,`M-30,0 C-36,${-h*.4} -20,${-h*.75} 24,${-h} C18,${-h*.7} 26,${-h*.35} 30,0 Z`,KL,{lw:8});kFill(g,`M6,0 C2,${-h*.4} 4,${-h*.7} 22,${-h*.94} C18,${-h*.7} 24,${-h*.35} 26,0 Z`,KS,{lw:0});kFill(g,`M-30,${-h*.34} L-54,${-h*.52} L-24,${-h*.54} Z`,KL,{lw:6});kLine(g,`M-12,-12 C-16,${-h*.4} -6,${-h*.6} 8,${-h*.8}`,6,KA)}g.restore()}});
