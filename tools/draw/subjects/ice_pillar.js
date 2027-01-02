// block of ice on a pallet, something is frozen inside; cracks say: break me
prop('ice_pillar',{w:360,h:420,foot:[180,345],upm:158,variants:3,shadow:[1.9,1.1],draw:(g,v)=>{const C='#bfe5f6',s='#7fb2e0';
 S(g,'M-120,30 L-112,4 L118,-2 L126,26 L60,62 L-58,64 Z',FH.wood,FH.woods,{lw:5.5,sh:[-6,-12],ang:0});for(const x of[-70,0,66])line(g,`M${x},2 L${x+2},60`,4);
 // top and two sides of the block
 S(g,'M-112,-214 L-40,-262 L112,-250 L104,-206 L0,-188 Z','#eefaff','#c0dff2',{lw:5.5,sh:[-4,-6]});
 S(g,'M-112,-214 L2,-188 L10,46 L-98,14 Z',C,s,{lw:6.5,sh:[-16,-14],in(h){h.save();h.globalAlpha=.7;const k='#3c66a4';
  if(v==0){S(h,fhBlob([[-92,-96],[-70,-122],[-34,-122],[-8,-98],[-34,-74],[-70,-74]]),k,null,{lw:0});S(h,'M-88,-98 L-116,-122 L-112,-96 L-118,-74 Z',k,null,{lw:0});h.fillStyle='#dff3fb';h.beginPath();h.arc(-28,-104,6,0,7);h.fill()}
  if(v==1){S(h,'M-86,-40 L-84,-116 C-70,-134 -34,-130 -22,-108 L-20,-26 Z',k,null,{lw:0});line(h,'M-86,-84 L-20,-76',8,{c:'#9ccbea',taper:0});S(h,star4(-54,-78,16),'#ffd66b',null,{lw:0})}
  if(v==2){S(h,'M-76,-20 L-74,-76 L-64,-96 L-64,-130 L-44,-128 L-44,-94 L-30,-70 L-32,-12 Z',k,null,{lw:0});S(h,'M-66,-56 L-40,-52 L-40,-26 L-68,-32 Z','#9ccbea',null,{lw:0})}h.restore();
  for(const[x,y,l]of[[-84,-196,90],[-62,-190,46]])line(h,`M${x},${y} L${x+4},${y+l}`,9,{c:'#f4fcff',taper:0})}});
 S(g,'M2,-188 L106,-208 L98,12 L10,46 Z',s,'#5588c6',{lw:6.5,sh:[-20,-8]});
 // cracks
 line(g,'M-30,-194 L-44,-150 L-20,-124 L-38,-84',6.5);line(g,'M-20,-124 L4,-112',5);line(g,'M54,-200 L44,-150 L66,-118 L50,-60 L64,-30',6.5);line(g,'M66,-118 L90,-104',5);line(g,'M44,-150 L22,-136',5);
 S(g,'M84,-212 L110,-216 L108,-176 L92,-188 Z','#eefaff','#c0dff2',{lw:4.4});
 fhSnow(g,[[-112,-212],[-96,-240],[-50,-268],[20,-266],[70,-262],[50,-240],[4,-232],[-20,-206],[-60,-214],[-84,-196]],{lw:5});
 fhTube(g,'M-116,-50 C-60,-32 -20,-16 8,-12 C40,-20 80,-32 106,-44',12,FH.cream,FH.creams,{lw:4.4});
 fhShard(g,[[-128,44],[-118,8],[-102,-10],[-88,18],[-84,50]],{c:C,s});fhShard(g,[[74,56],[84,22],[100,10],[116,40],[118,58]],{c:C,s})}});
shot('ice_chunk',{w:70,h:70,foot:[35,35],upm:170,frames:1,spin:5,lw:1.2,draw:g=>fhShard(g,[[-18,12],[-12,-12],[6,-22],[20,-2],[10,18]],{lw:4.4,sh:[-7,-6]})});
