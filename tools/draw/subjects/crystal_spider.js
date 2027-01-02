// Bohrspinne: kettle body on six drill legs, pink crystals on its back
{const leg=(g,hx,hy,kx,ky,fx,fy,t,w)=>{pipe(g,`M${hx},${hy} Q${(hx+kx)/2},${ky-14} ${kx},${ky}`,13,...MINE.brass);drill(g,kx,ky,fx,fy,w,t,undefined,undefined,4.4);S(g,`M${kx-15},${ky+2} C${kx-16},${ky-14} ${kx+14},${ky-16} ${kx+16},${ky} C${kx+12},${ky+14} ${kx-12},${ky+14} ${kx-15},${ky+2} Z`,...MINE.rust,{lw:4,sh:[-4,-5]})};
creature('crystal_spider',{w:460,h:330,foot:[230,275],upm:158,frames:8,seed:511,shadow:[1.5,.7],draw:(g,i)=>{const t=turn(i),step=p=>{const a=Math.sin(t+p),b=Math.cos(t+p);return[b*15,-Math.max(0,a)*22]},by=-Math.abs(Math.sin(t))*6,T=i/8*2;
 const L=(side,hx,kx,ky,fx,fy,p,w)=>{const[a,b]=step(p);leg(g,hx,-92+by,kx+a*.5,ky+by+b*.6,fx+a,fy+b,T+p,w)};
 L(-1,-26,-92,-172,-78,-20,Math.PI,27);L(1,30,94,-176,86,-20,0,27);
 L(-1,-42,-136,-152,-150,-2,0,30);L(1,44,142,-152,158,-2,Math.PI,30);
 g.save();g.translate(0,by);g.translate(0,-80);g.rotate(Math.sin(t)*.05);g.translate(0,80);
 shard(g,-34,-128,66,15,-.5);shard(g,30,-132,60,14,.42);shard(g,-4,-134,98,19,-.06);
 S(g,'M-74,-84 C-80,-124 -44,-152 2,-152 C50,-152 82,-122 74,-82 C66,-50 34,-40 0,-40 C-38,-40 -68,-52 -74,-84 Z',...MINE.rust,{lw:6,sh:[-18,-14],in(h){S(h,'M-90,-88 C-40,-72 40,-72 90,-90 L90,-74 C40,-56 -40,-56 -90,-72 Z',...MINE.steel,{lw:3.4,sh:[-6,-4]});line(h,'M-40,-150 C-50,-126 -52,-104 -48,-86',2.6);line(h,'M-58,-112 C-54,-126 -44,-134 -34,-138',5,{c:'#e6a987'})}});
 rivets(g,[[-52,-72],[-26,-66],[60,-74]]);
 lampEye(g,26,-104,24,{lid:2});lampEye(g,-16,-112,12,{lid:null});lampEye(g,58,-116,9,{lid:null});
 S(g,'M-22,-54 L40,-58 L36,-40 L24,-46 L16,-34 L6,-46 L-4,-34 L-14,-44 Z',...MINE.cream,{lw:3.6,sh:[-3,-4]});
 g.restore();
 L(-1,-58,-104,-118,-116,14,Math.PI*.9,32);L(1,60,112,-120,124,14,0,32)}})}
