// Netzspinne: tangled net on crab legs, glass floats as eyes
const C='#d9694c',Cs='#8b3a54';
creature('bog_spider',{w:600,h:420,foot:[295,365],upm:205,seed:941,lw:1.8,shadow:[1.5,.7],draw:(g,i)=>{const t=i/8,a=Math.sin(t*TAU),by=-5*Math.abs(Math.sin(t*TAU*1));
 const leg=(x,dx,ph,c,s,near)=>{const p=(t+ph)%1,st=p<.5?1-p*4:-1+(p-.5)*4,up=p<.5?0:Math.sin((p-.5)*TAU)*30,sd=Math.sign(dx),fx=x+dx+st*17,fy=(near?4:-16)-up,kx=x+dx*.66+st*9,ky=-118-up*.8+(near?8:0);
  limb(g,[x,-96+by],[(x+kx)/2,(-96+by+ky)/2-8],[kx,ky],[12,13,11],c,s,{lw:4.8,sh:[-3,-6]});
  S(g,`M${kx-sd*13},${ky-8} C${kx+sd*4},${ky-18} ${kx+sd*18},${ky-6} ${kx+sd*16},${ky+14} L${fx+sd*4},${fy} L${fx-sd*3},${fy-4} L${kx-sd*8},${ky+20} Z`,c,s,{lw:4.8,sh:[-4,-5]});line(g,`M${kx+sd*2},${ky+2} L${(kx+fx)/2+sd*3},${(ky+fy)/2-4}`,3.4,{c:'#f2a98a'})};
 for(const[x,d,p]of[[-44,-96,.5],[-20,-38,0],[40,70,.25]])leg(x,d,p,Cs,'#5f2848',false);
 // claws
 const claw=(x,y,k,c,s,o)=>{g.save();g.translate(x,y+by);g.rotate(-.25+a*.1*o);g.scale(k,k);fhTube(g,[[-46,24],[-20,26],[0,6]],17,c,s);g.save();g.rotate(-.12-.16*Math.max(0,a*o));S(g,'M-6,-4 C4,-40 42,-52 74,-34 C60,-30 48,-22 40,-10 L30,-18 L24,-4 L8,6 Z',c,s,{lw:5,sh:[-4,-9]});g.restore();S(g,'M-8,0 C10,-6 36,-8 62,-12 C62,10 38,24 12,20 C0,18 -8,10 -8,0 Z',c,s,{lw:5,sh:[-4,-7]});g.restore()};
 claw(128,-74,.8,Cs,'#5f2848',-1);
 g.save();g.translate(0,by);g.rotate(a*.035);g.translate(0,-36);g.translate(0,-120);g.scale(1.12,1.14);g.translate(0,120);
 // ball of net
 S(g,fhBlob([[-88,-96],[-84,-142],[-46,-180],[10,-188],[62,-170],[88,-128],[80,-82],[36,-58],[-34,-58],[-74,-70]]),'#6f9488','#42607a',{lw:6.4,sh:[-20,-18],in(h){const s0=seed;for(const[w,c]of[[9,INK],[5,'#e2d3a6']]){seed=s0;for(const d of['M-100,-130 C-50,-110 0,-80 30,-50','M-80,-176 C-20,-140 40,-90 70,-60','M-30,-196 C30,-160 70,-130 100,-90','M-100,-80 C-60,-110 -20,-150 0,-196','M-60,-50 C-20,-90 30,-140 60,-186','M0,-50 C40,-80 70,-110 96,-150'])line(h,d,w,{taper:0,heavy:0,c})}}});
 swMoss(g,[[-70,-160],[-36,-186],[10,-194],[40,-182],[14,-172],[-34,-164]],{len:13,gap:18});
 S(g,'M-58,-98 L-34,-110 L-26,-90 L-48,-78 Z',SW.plum,SW.plums,{lw:4});
 // float eyes
 for(const[x,y,r]of[[30,-146,21],[70,-136,18],[58,-104,11],[32,-108,9]]){S(g,fhBlob([[x-r,y],[x-r*.6,y-r*.8],[x+r*.4,y-r*.95],[x+r,y-r*.1],[x+r*.6,y+r*.8],[x-r*.4,y+r*.9]]),SW.glass,SW.glasss,{lw:5,sh:[-5,-6]});fhEye(g,x+2,y,r*.48,{hollow:0,lid:r>15?2:0,lw:6.5})}
 // mouth parts
 for(const[x,d]of[[40,-1],[62,1]])S(g,`M${x-7},-86 C${x+d*10},-78 ${x+d*10},-60 ${x-d*2},-50 C${x-d*4},-62 ${x-9},-72 ${x-7},-86 Z`,C,Cs,{lw:4});
 g.restore();
 for(const[x,d,p]of[[-64,-118,0],[-34,-58,.5],[30,40,.75]])leg(x,d,p,C,Cs,true);
 claw(104,-44,1.0,C,Cs,1);
}});
