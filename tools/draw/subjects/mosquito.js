// Pumpmücke: flying oil can, the spout is its sting
creature('mosquito',{w:560,h:490,foot:[260,455],upm:205,seed:921,lw:1.8,shadow:[.8,.4],draw:(g,i)=>{const t=i/8,a=Math.sin(t*TAU),f=[1,.35,-.45,.3][i%4],RD='#cf5240',RS='#7f3350';
 const wing=(x,y,k,c,s,o)=>{g.save();g.translate(x,y);g.rotate(o-f*.75);g.scale(k,k*(.75+.25*Math.abs(f)));S(g,'M0,4 C-26,-36 -66,-92 -128,-116 C-152,-118 -160,-96 -148,-76 C-120,-36 -60,-4 -2,14 Z',c,s,{lw:5,sh:[-7,-12],in(h){for(const d of['M-6,2 C-50,-40 -90,-76 -140,-96','M-40,-22 C-70,-34 -100,-44 -138,-64','M-60,-56 C-64,-46 -72,-38 -84,-32'])line(h,d,3.2,{c:s,taper:0})}});g.restore()};
 g.save();g.translate(0,a*8);
 wing(6,-262,.92,'#a9bfc9','#7186a6',.5);
 // wire legs
 for(const[x,l,p]of[[-46,58,0],[-16,70,1],[16,62,2],[40,46,3]]){const w=Math.sin(t*TAU+p)*7;fhTube(g,[[x,-150],[x-22,-132+w*.4],[x-14+w,-150+l],[x-26+w,-142+l]],5.5,FH.steel,null,{lw:3.4})}
 g.save();g.translate(0,-205);g.rotate(.1+.05*Math.cos(t*TAU));g.translate(0,205);
 // can
 S(g,'M-78,-238 C-50,-254 20,-254 50,-240 C60,-212 60,-172 48,-150 C18,-136 -50,-136 -76,-150 C-90,-178 -90,-212 -78,-238 Z',RD,RS,{lw:6.2,sh:[-16,-16],in(h){S(h,'M-94,-214 C-40,-202 20,-202 64,-214 L64,-176 C20,-164 -40,-164 -94,-176 Z','#efe0bd','#a9938e',{lw:3.4});line(h,'M-84,-160 C-40,-148 14,-148 54,-160',3.2)}});
 S(g,fhBlob([[-36,-204],[-20,-196],[-22,-178],[-38,-172],[-50,-182],[-46,-196]]),'#3a2a4a',null,{lw:0});
 S(g,'M-74,-242 C-62,-272 24,-276 44,-244 C10,-256 -40,-256 -74,-242 Z',RD,RS,{lw:5.4,sh:[-8,-7]});S(g,'M-32,-262 L-30,-282 L-4,-284 L0,-264 Z',SW.brass,SW.brasss,{lw:4.4});
 fhTube(g,[[-78,-228],[-112,-232],[-118,-190],[-84,-170]],10,RD,RS);
 // spout as sting, a drop at its end
 S(g,'M36,-228 C76,-226 104,-208 132,-178 L186,-112 L176,-106 L118,-162 C96,-182 70,-192 46,-190 Z',SW.brass,SW.brasss,{lw:5.4,sh:[-4,-9]});for(const[x,y]of[[76,-212],[106,-190]])line(g,`M${x},${y} L${x-12},${y+22}`,3.6);
 {const d=(t*2)%1;S(g,fhBlob([[184,-112+d*8],[193,-94+d*16],[185,-84+d*18],[177,-94+d*16]]),SW.lime,SW.limes,{lw:3.6})}
 // eye lamp
 S(g,fhBlob([[24,-236],[44,-258],[72,-248],[78,-222],[58,-206],[32,-212]]),FH.steel,FH.steels,{lw:5,sh:[-6,-6]});fhEye(g,54,-232,12,{lid:1.2,lw:6.5});
 g.restore();
 wing(-22,-250,1.06,'#dcebe6','#93b0b6',.42);
 g.restore()}});
