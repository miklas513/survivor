// dock robot that froze on the way, lies in the snow; no ink because nobody bumps into it
prop('frozen_traveller',{w:420,h:250,foot:[210,170],upm:150,variants:2,shadow:null,draw:(g,v)=>{const L='#8fa6cc',q=(d,f,s,o)=>fhSoft(g,d,f,s,L,o);
 fhDrift(g,176,46,v+4);
 g.save();g.rotate(v?.12:-.16);q('M-70,16 C-84,-34 -76,-84 -44,-108 C-10,-118 36,-112 58,-92 C78,-56 74,-14 54,18 Z','#a9b9d8','#8193bf',{sh:[-18,-10]});
 q('M-76,-72 C-30,-60 30,-60 70,-74 L70,-60 C30,-46 -30,-46 -78,-58 Z','#c0a99c','#93849c',{});
 g.fillStyle='#5d6ea2';g.beginPath();g.ellipse(v?-12:10,-84,15,13,0,0,7);g.fill();g.fillStyle='#8fa0cc';g.beginPath();g.ellipse(v?-14:8,-87,6,5,0,0,7);g.fill();line(g,'M-24,-34 L28,-38',5,{c:'#7285b4'});
 q('M-60,-100 C-50,-134 40,-136 50,-98 C20,-106 -30,-106 -60,-100 Z','#cf9f98','#9c7d9c',{});g.restore();
 line(g,'M66,-30 C104,-52 122,-84 120,-112',17,{c:'#a9b9d8',taper:0,heavy:0});for(const d of['M120,-108 L108,-136','M120,-108 L124,-140','M120,-108 L138,-130'])line(g,d,8,{c:'#a9b9d8',taper:0});
 q(fhBlob([[-70,-96],[-40,-122],[10,-126],[30,-112],[-20,-104]]),'#ffffff','#c3d5eb',{});
 g.save();g.translate(0,26);fhDrift(g,140,22,v+12);g.restore();
 for(const[x,l]of[[108,30],[88,22]])S(g,`M${x-5},-62 L${x},${-62+l} L${x+6},-64 Z`,'#d9f0f8',null,{lw:0})}});
