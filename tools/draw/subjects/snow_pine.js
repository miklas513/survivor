// snowed-in mast: yards with frozen sails hang like the branches of a fir
prop('snow_pine',{w:520,h:590,foot:[260,500],upm:128,variants:3,sway:.006,shadow:[2.1,1.1],draw:(g,v)=>{const lean=[.02,-.06,.05][v];
 fhDrift(g,120,58,v+2);g.save();g.rotate(lean);S(g,v==1?'M-19,-20 L-12,-372 L-2,-388 L4,-370 L12,-382 L15,-366 L20,-18 Z':'M-20,-20 L-11,-420 L11,-422 L20,-18 Z',FH.wood,FH.woods,{lw:6,sh:[-8,-4],in(h){line(h,'M-6,-400 C-4,-260 -8,-140 -8,-30',3)}});
 const tier=(y,w,d,k)=>{const q=(fhH(k,v+1)-.5)*.16;g.save();g.translate(0,y);g.rotate(q);
  const P=[[-w,-6]];for(let i=0;i<=6;i++){const t=i/6;P.push([w-2*w*t,d*(.62+.5*fhH(i,k+v*3))*(1-.25*Math.abs(t-.5)*2)])}
  S(g,`M${-w},-6 L${w},-10 `+P.slice(1).map((p,i)=>`Q${fhN(p[0]+w*.16)},${fhN(p[1]*.72)} ${fhN(p[0])},${fhN(p[1])}`).join(' ')+' Z',k%2?'#8fb0cc':'#7fa2c4','#56719f',{lw:5.5,sh:[-10,-16],ang:-1.5});
  S(g,`M${-w-16},-12 L${w+16},-18 L${w+15},-4 L${-w-15},3 Z`,FH.wood,FH.woods,{lw:5,ang:0,sh:[-3,-5]});
  fhSnow(g,[[-w-14,-10],[-w*.7,-30-d*.1],[-w*.2,-38-d*.12],[w*.3,-36-d*.1],[w*.8,-30],[w+16,-14],[w*.7,-2],[w*.35,d*.2],[0,d*.06],[-w*.4,d*.26],[-w*.75,0]],{lw:5,sh:[-8,-12]});
  fhIcicles(g,[[-w*.9,6,26,6],[-w*.55,d*.5,30,7],[w*.62,d*.4,34,7],[w*.95,2,22,5]],{lw:3.4});g.restore()};
 tier(-118,142,62,1);tier(-212,106,56,2);if(v!=1)tier(-298,72,48,3);else tier(-292,64,40,4);
 if(v==0){fhSnow(g,[[-16,-414],[-12,-434],[2,-444],[16,-432],[18,-414],[0,-408]],{lw:4.6})}
 if(v==2){S(g,`M0,-418 C30,-428 50,-408 84,-418 L70,-402 L86,-388 C52,-382 30,-396 2,-388 Z`,FH.red,FH.reds,{lw:4.6,sh:[-4,-7]});fhSnow(g,[[-14,-416],[0,-434],[14,-418],[0,-410]],{lw:4.4})}
 if(v==1){fhTube(g,[[60,-300],[88,-292],[92,-268]],6,FH.steel,null,{lw:3.6});S(g,'M78,-270 L106,-270 L102,-236 L82,-236 Z','#ffcf7a','#c98a4c',{lw:4.6});S(g,'M74,-270 L92,-286 L110,-270 Z',FH.navy,FH.navys,{lw:4})}
 g.restore();fhDrift(g,70,30,v+6)}});
