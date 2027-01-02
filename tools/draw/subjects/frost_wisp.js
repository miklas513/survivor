// Frostlaterne: torn off harbour lantern that breathes cold
creature('frost_wisp',{w:460,h:440,foot:[225,412],upm:205,seed:831,lw:1.8,shadow:[.8,.4],draw:(g,i)=>{const t=i/8,a=Math.sin(t*TAU),c=Math.cos(t*TAU),V='#b79cf0',Vs='#7a5cc0';g.save();g.translate(0,a*9);
 // broken chain streams behind
 const P=[];for(let k=0;k<6;k++)P.push([-18-k*25,-322-Math.sin(k*.6)*26+Math.sin(t*TAU-k*.9)*k*4.5]);
 P.forEach((p,k)=>{if(!k)return;const q=P[k-1],an=Math.atan2(p[1]-q[1],p[0]-q[0]);g.save();g.translate((p[0]+q[0])/2,(p[1]+q[1])/2);g.rotate(an);if(k%2)fhTube(g,'M-12,0 C-12,-11 12,-11 12,0 C12,11 -12,11 -12,0 Z',5,FH.steel,null,{lw:3.2,a:.4});else fhTube(g,'M-13,0 L13,0',6,FH.steel,FH.steels,{lw:3.2,a:.4});g.restore()});
 g.translate(0,-215);g.rotate(.13+c*.09);g.translate(0,215);
 // glass with the cold light
 S(g,'M-52,-262 C-66,-226 -66,-190 -50,-158 L50,-158 C66,-190 66,-226 52,-262 Z','#8a74d0','#5a48a0',{lw:5,sh:[-10,-8]});
 glow(g,'#cdb8ff',26,()=>{g.fillStyle='#d9caff';trace(g,wob(sample(fhShag([[-34,-168],[-44,-200],[-28,-232],[2,-252],[32,-232],[42,-198],[30,-168]],10,20,-.3+a*.3,3)),2));g.fill()});
 S(g,fhShag([[-24,-168],[-28,-196],[-8,-222],[16,-222],[30,-194],[22,-168]],8,18,-.2,8),'#fbf6ff',null,{lw:0});
 // angry face in the light
 fhEye(g,2,-214,8,{c:'#3a2468',hollow:0,hi:'#3a2468',lid:1.7,lw:5.5});fhEye(g,34,-214,7.5,{c:'#3a2468',hollow:0,hi:'#3a2468',lid:1.6,lw:5.5});
 S(g,fhBlob([[4,-190],[22,-196],[40,-188],[36,-174],[20,-168],[6,-176]]),'#3a2468',null,{lw:0});
 // bars
 for(const d of['M-52,-262 C-68,-226 -68,-190 -52,-156','M52,-262 C68,-226 68,-190 52,-156'])fhTube(g,d,9,FH.brass,FH.brasss);
 line(g,'M-20,-262 C-30,-226 -30,-190 -20,-158',6,{taper:0,heavy:0});
 // roof
 S(g,'M-74,-258 C-64,-284 -34,-296 -24,-312 L24,-312 C34,-296 66,-284 76,-258 C40,-246 -40,-246 -74,-258 Z','#b5607c','#6f3a68',{lw:6,sh:[-14,-10],in(h){line(h,'M-10,-310 C-18,-292 -30,-276 -36,-250',3);line(h,'M14,-310 C22,-292 32,-276 36,-250',3)}});
 S(g,'M-26,-308 L-20,-330 L20,-332 L26,-308 Z',FH.brass,FH.brasss,{lw:5});fhTube(g,'M-12,-330 C-16,-358 16,-358 12,-330',7,FH.brass,FH.brasss);
 fhSnow(g,[[-70,-266],[-48,-284],[-26,-302],[2,-300],[-8,-284],[-30,-274],[-44,-262]],{lw:3.8});
 // foot with icicles
 fhIcicles(g,[[-44,-136,38,9],[-18,-132,58,11],[12,-132,42,10],[38,-136,28,8]],{lw:3.6});
 S(g,'M-66,-162 C-30,-150 30,-150 66,-162 L58,-134 C28,-122 -28,-122 -58,-134 Z','#b5607c','#6f3a68',{lw:5.6,sh:[-10,-8]});fhRivets(g,[[-44,-144],[-14,-138],[18,-138],[46,-144]]);
 // cold breath
 const b=(t*2)%1;for(const[k,x,y,r]of[[0,74,-180,17],[1,104,-172,13],[2,130,-184,9]]){const e=b*16+k*2;S(g,fhBlob([[x+e-r,y+2],[x+e-r*.3,y-r],[x+e+r,y-r*.5],[x+e+r*1.2,y+r*.5],[x+e,y+r]]),'#ffffff','#b9b4ea',{lw:3.4,sh:[-4,-5]})}
 g.restore()}});
