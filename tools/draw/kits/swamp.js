// Sunken junkyard: moss, bottles, patches, hose heads, rags. Every name starts with sw.
const SW={moss:'#8fae5a',mosss:'#55784f',mud:'#8b6a5e',muds:'#54405e',skin:'#4b9a94',skins:'#2b5c76',rust:'#c26a44',rusts:'#77404f',wood:'#a98562',woods:'#68495c',rag:'#dccdb0',rags:'#9184a6',plum:'#9a6a94',plums:'#5d4174',glass:'#7fc4a4',glasss:'#437f86',lime:'#c8ee4a',limes:'#7fae34',brass:'#d09c4c',brasss:'#85566a'};
// hanging moss or weed from a line of points
function swMoss(g,P,o={}){S(g,fhShag(P,o.len||12,o.gap||18,o.sweep??-.05,o.salt||2),o.c||SW.moss,o.s||SW.mosss,{lw:o.lw??4.4,sh:[-5,-8]})}
// bottle, standing on its foot point
function swBottle(g,x,y,k,a,c=SW.glass,s=SW.glasss){g.save();g.translate(x,y);g.rotate(a);g.scale(k,k);S(g,'M-13,0 L-14,-34 C-14,-44 -6,-46 -5,-54 L-5,-68 L6,-68 L6,-54 C7,-46 15,-44 15,-34 L14,0 Z',c,s,{lw:4.4/k,sh:[-7,-5]});S(g,'M-6,-66 L-5,-78 L6,-78 L7,-66 Z',SW.wood,SW.woods,{lw:3.4/k});line(g,'M-7,-36 L-7,-12',3,{c:'#e9fff0'});g.restore()}
// rag with torn lower edge: x0..x1 at y, length l, swing w
function swRag(g,x0,x1,y,l,w,c,s,o={}){const n=o.n||4,d=(x1-x0)/n;let p=`M${x0},${y} L${x1},${y}`;for(let k=n;k>0;k--){const x=x0+d*k;p+=` L${fhN(x+w*(1-.05*k))},${fhN(y+l*(.78+.3*fhH(k,o.salt||1)))} L${fhN(x-d*.45+w)},${fhN(y+l*(.56+.16*fhH(k,o.salt||4)))}`}p+=` L${fhN(x0+w)},${fhN(y+l*.9)} Z`;S(g,p,c,s,{lw:o.lw||5,sh:o.sh||[-8,-8],in:o.in})}
// snapping brass nozzle with an eye; looks to the right. open 0..1, k size
function swNozzle(g,x,y,a,open,k,o={}){const c=o.c||SW.brass,s=o.s||SW.brasss;g.save();g.translate(x,y);g.rotate(a);g.scale(k,k);
 g.save();g.rotate(open*.5);S(g,'M-10,6 C20,14 62,16 92,10 C102,16 100,32 88,36 C50,44 8,40 -14,26 Z',c,s,{lw:5.6/k,sh:[-6,-9]});fhTeeth(g,[18,14],[90,12],4,-16,{lw:3/k});g.restore();
 if(o.spit){S(g,fhBlob([[66,2],[104,-8+open*10],[140,4],[168,-4],[172,18],[138,26],[100,24],[70,14]]),SW.lime,SW.limes,{lw:4.6/k,sh:[-6,-8]});for(const[u,v,r]of[[196,2,9],[190,30,7]])S(g,fhBlob([[u-r,v],[u,v-r],[u+r,v],[u,v+r]]),SW.lime,SW.limes,{lw:3.6/k})}
 g.save();g.rotate(-open*.3);S(g,'M-34,18 C-46,-16 -24,-44 14,-44 C36,-42 46,-30 56,-24 L100,-20 C110,-12 108,4 98,8 C62,10 20,14 -6,16 C-14,22 -26,24 -34,18 Z',c,s,{lw:5.8/k,sh:[-9,-13]});fhTeeth(g,[34,10],[98,6],4,17,{lw:3/k,salt:5});
 for(const q of[-24,-12])line(g,`M${q},-36 C${q-8},-16 ${q-8},2 ${q},18`,4/k,{c:s,taper:0});S(g,'M70,-24 L74,-36 L92,-34 L92,-20 Z',FH.steel,FH.steels,{lw:3.6/k});
 fhEye(g,22,-18,10,{lw:7/k,lid:1.2});
 if(o.valve){line(g,'M2,-42 L2,-58',6/k,{taper:0,heavy:0});g.save();g.translate(2,-62);S(g,'M-24,-5 C-10,-12 12,-12 24,-4 C26,4 10,6 -2,5 C-14,6 -26,4 -24,-5 Z',FH.red,FH.reds,{lw:4.4/k});g.restore()}g.restore();g.restore()}
