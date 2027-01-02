// Taucherkröte: toad in a diving helmet, hops
creature('toad',{w:480,h:430,foot:[235,375],upm:196,seed:911,lw:1.75,shadow:[1.2,.6],draw:(g,i)=>{
 // one hop in eight pictures: crouch, push, fly, fly, land, squash, rest
 const J=[[0,.9,0],[0,.8,-.05],[-26,1.1,-.16],[-58,1.08,-.08],[-52,1.03,.06],[-20,1.02,.12],[0,.84,.05],[0,.94,0]][i],h=J[0],q=J[1],air=-h/58,C=SW.skin,Cs=SW.skins;
 const hind=(x,c,s)=>{const fx=x-34-air*46,fy=h*.72+(air>.1?10:0);fhTube(g,[[x-4,-58*q+h],[x-58-air*10,-66*q+h*.9],[x-44-air*40,-24+fy*1]],26,c,s);S(g,`M${fx-32},${fy-12} C${fx-10},${fy-24} ${fx+18},${fy-20} ${fx+42},${fy-4} L${fx+48},${fy+4} L${fx+26},${fy+2} L${fx+22},${fy+9} L${fx+4},${fy+3} L${fx-6},${fy+9} L${fx-34},${fy+4} Z`,c,s,{lw:4.8,sh:[-5,-5]})};
 const fore=(x,c,s)=>{const fx=x+20+air*34,fy=h*.9+air*-4;fhTube(g,[[x,-60*q+h],[x+22+air*16,-36*q+h],[fx,-10+fy]],19,c,s);S(g,`M${fx-14},${fy-14} C${fx},${fy-20} ${fx+16},${fy-14} ${fx+30},${fy} L${fx+16},${fy+1} L${fx+10},${fy+8} L${fx},${fy+2} L${fx-14},${fy+6} Z`,c,s,{lw:4.6,sh:[-4,-4]})};
 hind(4,Cs,'#1f4260');fore(70,Cs,'#1f4260');
 g.save();g.translate(0,h);g.rotate(J[2]);g.scale(2-q,q);
 // fat body with warts and belly
 S(g,fhBlob([[-112,-46],[-116,-92],[-82,-140],[-24,-158],[40,-150],[84,-110],[86,-58],[50,-20],[-30,-14],[-86,-20]]),C,Cs,{lw:6.5,sh:[-20,-20]});
 S(g,fhBlob([[-30,-20],[-10,-52],[40,-66],[78,-62],[74,-34],[40,-18]]),'#e8dcb2','#a99a9c',{lw:0,sh:[-8,-8]});
 for(const[x,y,r]of[[-84,-96,13],[-58,-122,10],[-52,-76,11],[-92,-58,8],[-22,-98,9]])S(g,fhBlob([[x-r,y],[x,y-r],[x+r,y],[x,y+r*.9]]),'#a8c866','#5d8a5c',{lw:3.6,sh:[-3,-4]});
 // air bottle on the back
 g.save();g.translate(-60,-142);g.rotate(-.45);S(g,'M-42,-10 C-48,-34 -34,-44 -10,-42 L26,-40 C42,-36 44,-14 30,-6 L-22,-2 C-34,0 -40,-4 -42,-10 Z',FH.red,FH.reds,{lw:5.4,sh:[-6,-10]});line(g,'M-18,-42 C-24,-28 -24,-14 -18,-2',3.4);S(g,'M28,-34 L44,-34 L46,-16 L30,-14 Z',FH.steel,FH.steels,{lw:4});g.restore();
 fhTube(g,[[-22,-186],[4,-204],[20,-198]],11,SW.plum,SW.plums);
 // helmet
 S(g,fhBlob([[2,-130],[0,-176],[28,-212],[74,-218],[112,-192],[120,-146],[98,-112],[46,-106]]),SW.brass,SW.brasss,{lw:6.5,sh:[-16,-18]});
 S(g,'M-10,-116 C30,-96 84,-92 120,-112 L124,-94 C86,-70 24,-74 -14,-98 Z',SW.brass,SW.brasss,{lw:5,sh:[-6,-8]});fhRivets(g,[[6,-98],[38,-87],[74,-84],[106,-92]],3);
 S(g,fhBlob([[34,-154],[46,-186],[80,-192],[108,-170],[106,-138],[76,-124],[46,-130]]),'#f0d99a',SW.brasss,{lw:5,sh:[-4,-6]});
 S(g,fhBlob([[46,-154],[56,-176],[80,-180],[97,-164],[96,-142],[76,-134],[56,-138]]),'#234a5e','#17324a',{lw:4.4});
 fhEye(g,64,-158,8.5,{hollow:0,lid:1.5});fhEye(g,86,-157,7.5,{hollow:0,lid:1.5});line(g,'M58,-142 Q76,-136 92,-143',3.6,{c:'#9fd6c6'});line(g,'M54,-170 L64,-180',4,{c:'#d9f4ee'});
 S(g,'M44,-212 L42,-228 L66,-232 L70,-216 Z',SW.brass,SW.brasss,{lw:4.4});
 g.restore();
 hind(-36,C,Cs);fore(36,C,Cs);
}});
