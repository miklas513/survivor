// swamp tree whose roots hold on to scrap
prop('mangrove',{w:640,h:560,foot:[310,450],upm:126,variants:3,sway:.008,shadow:[2.3,1.2],draw:(g,v)=>{const B='#87706a',Bs='#533f5a',bend=[10,-34,46][v];
 const root=(x,y,h,w,c=B,s=Bs)=>{fhTube(g,[[bend*.2+x*.1,-h],[x*.55,-h*.92],[x*.95,-h*.42],[x,y]],w,c,s,{lw:4.6});S(g,fhBlob([[x-w*.9,y+2],[x-w*.5,y-w*.6],[x+w*.5,y-w*.6],[x+w*.9,y+3],[x,y+w*.5]]),c,s,{lw:0})};
 root(-74,-22,120,20,Bs,'#40304c');root(62,-26,126,20,Bs,'#40304c');
 // scrap in the grip of the roots
 if(v==0){const d=[];for(let i=0;i<18;i++){const a=i/18*TAU,r=i%2?52:39;d.push([Math.cos(a)*r,-34+Math.sin(a)*r])}S(g,fhPath(d),SW.rust,SW.rusts,{lw:5.5,sh:[-10,-10]});S(g,fhBlob([[-16,-34],[0,-50],[16,-34],[0,-18]]),'#4a3a52',null,{lw:4.4})}
 if(v==1){S(g,'M-58,-4 L-54,-84 L30,-90 L40,-8 Z',FH.steel,FH.steels,{lw:5.5,sh:[-10,-10]});S(g,fhBlob([[-36,-46],[-12,-70],[16,-48],[-8,-22]]),'#3a4468',null,{lw:4.6});line(g,'M-26,-52 L-8,-64',4,{c:'#dff0e6'});fhRivets(g,[[-46,-74],[22,-80],[28,-18],[-46,-16]],3.4)}
 if(v==2){fhTube(g,fhBlob([[-44,-36],[-26,-70],[8,-78],[40,-52],[42,-18],[10,4],[-28,-2]]),24,'#5b5672','#3a3455',{lw:5});swBottle(g,58,4,.9,.35,'#d98a5a','#8a4b52')}
 root(-112,6,140,27);root(-40,22,120,22);root(104,8,142,27);root(38,26,124,22);
 // trunk and branches
 S(g,`M-40,-104 C-30,-160 ${bend-44},-200 ${bend-26},-270 L${bend+24},-272 C${bend+30},-210 44,-170 46,-104 C20,-84 -20,-84 -40,-104 Z`,B,Bs,{lw:6.5,sh:[-16,-6],in(h){line(h,`M-10,-100 C0,-160 ${bend-16},-210 ${bend-6},-264`,3.6);line(h,`M22,-110 C22,-160 ${bend+8},-210 ${bend+10},-250`,3.4)}});
 fhTube(g,[[bend-6,-236],[bend-60,-272],[bend-104,-284]],17,B,Bs);fhTube(g,[[bend+8,-240],[bend+58,-278],[bend+98,-280]],15,B,Bs);
 // flat crowns with hanging moss
 const crown=(x,y,w,h,c,s,k)=>{const P=[];for(let i=0;i<7;i++){const t=i/6;P.push([x-w+2*w*t,y-h*(.35+.65*Math.sin(Math.PI*t))*(.85+.3*fhH(i,k))])}swMoss(g,[...P,[x+w*.9,y+6],[x+w*.3,y+14],[x-w*.3,y+12],[x-w*.9,y+6]],{c,s,len:24,gap:24,lw:6,salt:k});for(let i=0;i<5;i++)line(g,`M${fhN(x-w*.6+i*w*.28)},${fhN(y-h*(.3+.35*fhH(i,k+2)))} q9,-9 20,-3`,4,{c:s})};
 crown(bend-112,-276,84,58,'#6f9468','#41665e',v+2);crown(bend+104,-276,80,54,'#6f9468','#41665e',v+5);crown(bend,-300,118,84,'#86a868','#4f7560',v+9);
 for(const[x,l]of[[bend-60,46],[bend+40,60],[bend+120,36]])S(g,`M${x-7},-286 C${x-9},${-286+l*.6} ${x-3},${-286+l} ${x},${-286+l+8} C${x+5},${-286+l} ${x+9},${-286+l*.5} ${x+7},-286 Z`,'#a9c274','#6c8f5c',{lw:3.8});
 S(g,fhBlob([[-120,20],[-90,8],[-70,18],[-92,30]]),'#a3b96c',null,{lw:0});S(g,fhBlob([[60,34],[90,20],[122,26],[96,40]]),'#a3b96c',null,{lw:0})}});
