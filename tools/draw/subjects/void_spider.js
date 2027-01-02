// Sternenspinne: a star picture that crawls; lines are its legs, stars its joints
{const star=(g,x,y,r,a=0)=>S(g,star4(x,y,r,a),SHD.star,'#ffb4e0',{lw:4,sh:[-r*.2,-r*.2]}),beam=(g,x0,y0,x1,y1,w=7)=>pipe(g,`M${x0},${y0} L${x1},${y1}`,w,'#d9d0ff','#8f7fd0',{ol:6});
creature('void_spider',{w:480,h:340,foot:[240,290],upm:160,frames:8,seed:621,shadow:[1.5,.7],draw:(g,i)=>{const t=turn(i),by=-Math.abs(Math.sin(t))*7;rimmed(g,4,'#a79be6',g=>{
 const leg=(hx,hy,kx,ky,fx,fy,p)=>{const a=Math.sin(t+p),c=Math.cos(t+p),K=[kx+c*8,ky+by-Math.max(0,a)*12],F=[fx+c*16,fy-Math.max(0,a)*24];beam(g,hx,hy+by,K[0],K[1]);beam(g,K[0],K[1],F[0],F[1],6);star(g,K[0],K[1],22,a*.3);star(g,F[0],F[1]-8,16,.3)};
 leg(-20,-104,-84,-186,-96,-18,0);leg(20,-104,90,-184,100,-18,Math.PI);leg(-34,-96,-134,-158,-160,-4,Math.PI);leg(34,-96,140,-156,166,-4,0);
 g.save();g.translate(0,by);g.rotate(Math.sin(t)*.04);
 // rear body, a big star of night
 S(g,'M-10,-208 L14,-166 L62,-166 L40,-128 L58,-88 L10,-94 L-26,-68 L-36,-110 L-76,-130 L-38,-156 Z',SHD.night,SHD.deep,{lw:6.5,sh:[-12,-10],in(h){skyIn(h,-60,-190,50,-80,12)}});
 for(const[a,b,c,d]of[[-6,-178,-30,-136],[-30,-136,8,-118],[8,-118,34,-148],[34,-148,-6,-178]])line(g,`M${a},${b} L${c},${d}`,3.4,{c:'#d9d0ff',taper:0,heavy:0});for(const[x,y,r]of[[-6,-178,12],[-30,-136,10],[8,-118,9],[34,-148,13]])star(g,x,y,r);
 // head
 S(g,'M-40,-92 C-44,-118 -16,-128 6,-126 C34,-126 54,-112 50,-86 C46,-62 26,-52 4,-52 C-20,-52 -38,-66 -40,-92 Z',SHD.night,SHD.deep,{lw:6,sh:[-12,-10],in(h){line(h,'M-28,-100 C-22,-112 -8,-118 8,-117',6,{c:'#8f86dc'})}});
 ghostEye(g,'M10,-88 C12,-104 36,-106 38,-90 C38,-74 12,-74 10,-88 Z');ghostEye(g,'M-24,-88 C-22,-100 -4,-102 -2,-88 C-2,-76 -22,-76 -24,-88 Z');ghostEye(g,'M-2,-108 a5,5 0 1,1 10,1 a5,5 0 1,1 -10,-1 Z');ghostEye(g,'M24,-112 a4,4 0 1,1 8,1 a4,4 0 1,1 -8,-1 Z');g.fillStyle=INK;for(const[x,y,r]of[[28,-87,5],[-10,-87,4]]){g.beginPath();g.arc(x,y,r,0,7);g.fill()}
 S(g,'M-14,-58 L-8,-34 L2,-54 Z','#fff4fb','#a99bd6',{lw:3.6});S(g,'M14,-56 L24,-32 L30,-58 Z','#fff4fb','#a99bd6',{lw:3.6});
 g.restore();leg(-36,-78,-112,-122,-124,12,0);leg(40,-78,122,-122,136,12,Math.PI)})}})}
