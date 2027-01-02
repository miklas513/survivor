// swollen float full of poison, breathes before it bursts
prop('spore_pod',{w:400,h:360,foot:[200,290],upm:150,variants:1,frames:4,fps:4,shadow:[1.9,1.1],draw:(g,v,f)=>{const k=[1,1.035,1.07,1.035][f],C='#b0629c',Cs='#6a3c7a';
 fhSoft(g,fhBlob([[-136,10],[-90,-22],[0,-32],[90,-22],[136,12],[80,46],[-80,46]]),'#9aa56c','#7c8760','#7c8760',{lw:0});
 // rope in a ring around the foot
 fhTube(g,fhBlob([[-108,6],[-60,-20],[60,-20],[108,8],[50,34],[-54,34]]),17,SW.rag,SW.rags,{rings:16});
 g.save();g.scale(k,k*(2-k)+(k-1)*1.3);
 S(g,fhBlob([[-88,2],[-116,-58],[-104,-128],[-50,-178],[24,-184],[88,-150],[114,-88],[102,-20],[60,18],[-40,22]]),C,Cs,{lw:7,sh:[-28,-28],in(h){for(const d of['M-10,-190 C-70,-130 -78,-50 -40,26','M-4,-190 C4,-120 6,-40 4,30','M2,-190 C66,-140 76,-50 52,24'])line(h,d,5,{c:'#4d2b60',taper:0});}});
 // glowing boils
 for(const[x,y,r]of[[-62,-98,23],[40,-122,19],[70,-58,24],[-22,-40,18],[-84,-34,13],[22,-74,12],[-16,-142,14]]){const q=r*(.92+.12*((f+(x>0?1:0))%3)),O=[];for(let j=0;j<7;j++)O.push([x+Math.cos(j*.9)*q*(1+.1*fhH(j,r)),y+Math.sin(j*.9)*q]);S(g,fhBlob(O),SW.lime,SW.limes,{lw:4.6,sh:[-5,-6]});g.fillStyle='#fbffe0';g.beginPath();g.ellipse(x-q*.3,y-q*.35,q*.26,q*.18,-.5,0,7);g.fill()}
 // valve, patch, crooked worried face
 S(g,'M-24,-178 L-20,-206 L22,-208 L26,-180 Z',SW.brass,SW.brasss,{lw:5.4,sh:[-6,-5]});S(g,'M-38,-206 L40,-210 L40,-222 L-38,-218 Z',FH.red,FH.reds,{lw:4.6});
 line(g,`M26,-204 q22,-4 30,${-14-f*2}`,5,{c:SW.limes});S(g,fhBlob([[56,-232-f*5],[66,-246-f*5],[78,-234-f*5],[68,-222-f*5]]),SW.lime,SW.limes,{lw:3.8});
 g.restore()}});
shot('pod_shred',{w:110,h:90,foot:[55,45],upm:170,frames:1,spin:6,lw:1.2,draw:g=>S(g,'M-36,6 L-28,-20 L-8,-10 L10,-26 L36,-10 L24,4 L32,20 L4,12 L-16,24 Z','#b0629c','#6a3c7a',{lw:4.6,sh:[-7,-7]})});
