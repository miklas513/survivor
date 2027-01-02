// Der Seelenfresser: floating deep-sea angler fish, little souls are caught in its ship's lantern
creature('soul_eater',{w:960,h:700,foot:[470,640],upm:160,frames:8,seed:661,lw:1.4,shadow:[2.6,1.1],draw:(g,i)=>{const t=turn(i),a=Math.sin(t),c=Math.cos(t),F='#5a3a92',Fs='#33205f',B='#c49be0',y=a*12;rimmed(g,6,SHD.edge,g=>{g.translate(0,y-6);g.rotate(c*.025);
 // tail sail
 S(g,`M-190,-250 C-230,-270 ${-280+c*14},-340 ${-346+c*22},-350 C${-326+c*18},-316 ${-330+c*16},-290 ${-338+c*14},-262 L${-318+c*12},-250 L${-340+c*14},-226 C${-332+c*14},-196 ${-340+c*18},-160 ${-356+c*22},-136 C${-290+c*14},-146 -236,-196 -184,-206 Z`,'#a8549e','#64307e',{lw:7,sh:[-6,-16],in(h){for(const k of[-320,-284,-226,-176])line(h,`M-190,-228 Q-260,${(k-228)/2} ${-340+c*16},${k}`,4)}});
 // back fin: torn sail on spines
 S(g,`M-130,-390 C-150,-440 ${-150+c*6},-480 ${-120+c*10},-520 L-86,-476 L${-50+c*8},-536 L-20,-478 L${26+c*6},-520 L40,-440 L70,-410 Z`,'#a8549e','#64307e',{lw:7,sh:[-8,-14],in(h){for(const[x,q]of[[-118,-516],[-48,-530],[28,-514]])line(h,`M${x*.5-30},-390 L${x+c*8},${q}`,5)}});
 // rod with the lantern
 const lx=262+a*10,ly=-438+c*8;pipe(g,`M70,-420 C70,-560 190,-620 ${lx-4},${ly-74}`,15,F,Fs);
 // body
 S(g,'M-210,-236 C-206,-330 -130,-420 10,-430 C90,-432 150,-400 186,-352 L214,-300 C150,-270 90,-240 60,-190 C80,-140 140,-110 196,-96 C150,-50 60,-30 -30,-44 C-130,-62 -206,-140 -210,-236 Z',F,Fs,{lw:9,sh:[-20,-34],in(h){skyIn(h,-190,-390,60,-110,18,{haze:5});for(const[x,q,r]of[[-120,-210,15],[-70,-170,11],[-140,-280,12],[-60,-330,10]]){h.fillStyle=B;h.globalAlpha=.75;h.beginPath();h.ellipse(x,q,r,r*.8,.4,0,7);h.fill();h.globalAlpha=1}dry(h,40,-404,120,.3,26,B,.5)}});
 S(g,'M-60,-66 C0,-44 90,-50 196,-96 C160,-40 70,-16 -20,-36 Z',B,'#8a62b4',{lw:5,sh:[-6,-10]});
 // mouth
 S(g,'M210,-302 C150,-280 86,-244 58,-190 C76,-140 136,-108 198,-94 C190,-130 182,-150 182,-196 C184,-240 194,-274 210,-302 Z','#2a1030',null,{lw:7,in(h){S(h,'M70,-170 C110,-170 160,-150 190,-118 L180,-80 L70,-110 Z','#e0679c','#9c3a7c',{lw:4,sh:[-4,-8]})}});
 const tooth=(x,q,l,r,w=15)=>{g.save();g.translate(x,q);g.rotate(r);S(g,`M${-w},-4 L0,${l} L${w},-6 Z`,'#fff4e6','#cdb3d8',{lw:4.6,sh:[-5,-2]});g.restore()};
 tooth(198,-294,64,.1,13);tooth(162,-278,50,.05);tooth(124,-256,58,-.05);tooth(92,-226,38,-.25,12);tooth(184,-104,-62,.2,-14);tooth(146,-116,-46,.15,-14);tooth(108,-136,-44,.1,-13);tooth(78,-160,-28,.3,-10);
 line(g,'M214,-304 C150,-280 84,-246 56,-190 C78,-136 140,-108 202,-92',9,{c:B,taper:0,heavy:0});
 // eye
 S(g,'M40,-334 C38,-378 104,-388 114,-342 C116,-302 48,-292 40,-334 Z','#f1e6ff','#a99bd6',{lw:6.5,sh:[-6,8]});g.fillStyle='#d23c9c';g.beginPath();g.ellipse(88,-336,17,20,0,0,7);g.fill();g.fillStyle=INK;g.beginPath();g.ellipse(91,-335,7,15,0,0,7);g.fill();g.fillStyle='#fff';g.beginPath();g.arc(84,-345,4.4,0,7);g.fill();line(g,'M26,-370 C60,-392 100,-384 130,-352',14,{taper:0});line(g,'M26,-368 C60,-390 100,-382 128,-352',7,{c:F,taper:0});
 // gill slits, stitched scar
 for(const k of[0,1,2])line(g,`M${-20-k*26},-250 C${-36-k*26},-220 ${-36-k*26},-190 ${-18-k*26},-160`,6);line(g,'M-150,-330 L-104,-360',4.4,{c:B});for(const k of[0,1,2])line(g,`M${-148+k*16},${-342-k*10} l12,18`,4,{c:B});
 // side fin
 grp(g,-40,-150,0,0,a*.28,()=>S(g,'M-20,-170 C-60,-150 -116,-110 -140,-50 L-108,-62 L-104,-30 L-72,-56 L-56,-26 L-38,-62 C-14,-80 4,-110 4,-140 Z','#a8549e','#64307e',{lw:6.5,sh:[-8,-12],in(h){line(h,'M-14,-150 L-106,-36',4);line(h,'M-10,-140 L-58,-34',4)}}));
 // lantern with souls
 g.save();g.translate(lx,ly);g.rotate(-a*.12);line(g,'M-22,-62 C-20,-90 20,-90 22,-62',8,{taper:0});S(g,'M-40,-44 C-34,-70 34,-72 40,-44 Z',MINE.brass[0],MINE.brass[1],{lw:6,sh:[-6,-6]});S(g,'M-38,-46 L38,-46 L44,34 L-44,34 Z','#ffe3a0','#f3ab62',{lw:6,sh:[-12,-8]});
 for(const[x,q,s,p]of[[-14,8,1,0],[18,-14,.8,2]]){const d=Math.sin(t+p)*5;S(g,`M${x-13*s},${q+16*s+d} C${x-16*s},${q-18*s+d} ${x+16*s},${q-18*s+d} ${x+13*s},${q+16*s+d} L${x+5*s},${q+9*s+d} L${x},${q+18*s+d} L${x-5*s},${q+9*s+d} Z`,'#fff','#d8c8f0',{lw:3.4,sh:[-3,-3]});g.fillStyle=INK;g.beginPath();g.arc(x-4*s,q-3*s+d,2.3,0,7);g.arc(x+5*s,q-3*s+d,2.3,0,7);g.fill()}
 for(const x of[-22,20])line(g,`M${x},-46 L${x*1.15},34`,5,{taper:0});S(g,'M-50,32 L50,32 L42,50 L-42,50 Z',MINE.brass[0],MINE.brass[1],{lw:6,sh:[-6,-4]});g.restore();
 })}});
