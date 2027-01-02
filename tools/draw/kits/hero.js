// Heroes: one skeleton of poses for all, each hero brings its own clothes, head, hat and weapon.
const H_STEEL='#c9cede',H_STEEL_SHADE='#7f87a8',H_SKIN=['#f4cbaa','#c48792'],H_BOOT=['#7a4f45','#4b2f43'];
const H_SLOTS=['weapon','helmet','chest','gloves','boots','amulet'];
const H_CLIPS={stand:[0,4],walk:[4,8],swing:[12,5],dash:[17,1],back_stand:[18,2],back_walk:[20,8]};
const heroDots=(g,l,r=3,c=INK)=>{g.fillStyle=c;for(const[x,y]of l){trace(g,wob(sample(`M${x-r},${y} A${r},${r} 0 1 1 ${x+r},${y} A${r},${r} 0 1 1 ${x-r},${y} Z`,1),.5));g.fill()}};
function heroStitch(g,l,c=PAPER,w=2.6){for(const[a,b,x,y]of l)line(g,`M${a},${b} L${x},${y}`,w,{c})}
function heroHand(g,x,y,a,c=H_SKIN,k=1){g.save();g.translate(x,y);g.rotate(a);g.scale(k,k);S(g,'M-16,-6 C-10,-18 10,-18 16,-4 C18,10 4,18 -8,15 C-18,12 -20,2 -16,-6 Z',c[0],c[1],{lw:4,sh:[-4,-4]});line(g,'M-2,-15 L1,-3',2);line(g,'M7,-13 L9,-1',2);g.restore()}
function heroOnFoot(g,f,k,d){g.save();g.translate(f[0],f[1]);g.rotate(f[2]);g.scale(k,k);g.translate(-78,-7);d();g.restore()}
function heroBoot(g,f,c=H_BOOT,k=1){heroOnFoot(g,f,k,()=>S(g,'M56,-38 C68,-32 80,-32 91,-37 C96,-24 116,-18 130,-10 C134,0 128,6 112,7 L58,7 C50,-6 52,-22 56,-38 Z',c[0],c[1],{lw:5}))}
function heroLeg(g,hip,f,o={}){const k=o.k||1,an=rot(-4*k,-42*k,f[2]),b=[f[0]+an[0],f[1]+an[1]],n=joint(hip,b,o.len||58,-1);limb(g,hip,n,b,o.w||[20,17,14],(o.pants||['#4b4a78'])[0],(o.pants||[0,'#2e2d55'])[1]);
 if(o.wrap)for(const t of[.55,.7,.85]){const x=n[0]+(b[0]-n[0])*t,y=n[1]+(b[1]-n[1])*t;line(g,`M${x-14},${y-1} Q${x},${y+5} ${x+14},${y-2}`,3,{c:'#e8dfcb'})}
 if(o.foot)heroOnFoot(g,f,k,()=>o.foot(g));else heroBoot(g,f,o.boot,k);heroFootGear(g,f,k)}
function heroFootGear(g,f,k=1){gear(g,'boots',()=>heroOnFoot(g,f,k,()=>{S(g,'M54,-40 C66,-34 82,-34 92,-39 C100,-26 120,-20 133,-9 C136,2 128,8 112,8 L58,8 C49,-6 50,-24 54,-40 Z',H_STEEL,H_STEEL_SHADE,{lw:4.5});line(g,'M55,-31 C66,-25 82,-25 95,-30',6.5,{c:TRIM,taper:0});S(g,'M98,-12 L108,-21 L119,-10 L108,-1 Z',ACCENT,ACCENT_SHADE,{lw:2.5})}))}
function heroWrist(g,x,y,a,k=1){gear(g,'gloves',()=>{g.save();g.translate(x,y);g.rotate(a);g.scale(k,k);S(g,'M-20,-14 C-8,-22 10,-22 20,-12 L18,10 C6,18 -10,18 -20,10 Z',H_STEEL,H_STEEL_SHADE,{lw:4,sh:[-4,-5]});line(g,'M-16,-11 C-6,-17 8,-17 16,-10',5,{c:TRIM,taper:0});S(g,'M-5,1 L2,-8 L9,1 L2,9 Z',ACCENT,ACCENT_SHADE,{lw:2.4});g.restore()})}
// m: [x, y, width, height] moves and stretches the plate for broad or slim heroes
const heroFit=(g,m,f)=>{const[x,y,a,b]=m||[0,0,1,1];g.save();g.translate(6+x,-180+y);g.scale(a,b??a);g.translate(-6,180);f();g.restore()};
function heroChest(g,back,m){gear(g,'chest',()=>heroFit(g,m,()=>{S(g,'M-38,-214 C-30,-200 40,-198 50,-216 C56,-190 54,-164 48,-146 C30,-128 -14,-128 -34,-146 C-44,-166 -44,-192 -38,-214 Z',H_STEEL,H_STEEL_SHADE,{lw:5,sh:[-8,-8]});line(g,'M-33,-150 C-12,-134 28,-134 46,-150',7,{c:TRIM,taper:0});if(back)line(g,'M6,-206 L6,-138',3);else{line(g,'M6,-196 C4,-180 6,-160 6,-140',3);S(g,'M-12,-176 L7,-194 L26,-175 L7,-156 Z',ACCENT,ACCENT_SHADE,{lw:3.4,sh:[-3,-4]})}}))}
function heroAmulet(g,back,m){gear(g,'amulet',()=>heroFit(g,m,()=>{if(back)return line(g,'M-34,-214 C-16,-204 24,-204 42,-216',4.5,{c:TRIM,taper:0});line(g,'M-30,-202 C-10,-180 30,-180 50,-204',4.5,{c:TRIM,taper:0});S(g,'M0,-184 L12,-196 L24,-183 L12,-162 Z',ACCENT,ACCENT_SHADE,{lw:3})}))}
// builds the 18 front and 10 back poses from a few key poses
function heroPoses(o){const F=[],s=o.stand,w=o.walk,add=(p,q)=>p&&[p[0]+q[0],p[1]+q[1]];
 for(let i=0;i<4;i++){const k=Math.sin(i/4*TAU);F.push({f1:[-50,2,0],f2:[44,6,0],...s,h:add(s.h,[0,k*3]),b:add(s.b,[0,k*2.5]),dy:(s.dy??6)+k*3,w:i/4,wa:s.wa??12,bob:k*.5,still:1})}
 for(let i=0;i<8;i++){const t=i/8,b=Math.cos(t*4*Math.PI),c=Math.sin(t*TAU)*(w.arms||0);F.push({...w,h:add(w.h,[c,b*4]),b:add(w.b,[-c,-b*5]),a:(w.a||0)+b*3,ba:(w.ba||0)-b*3,dy:(w.dy??4)+b*(w.jump||7),f1:runFoot(t+.5,w.step,w.lift),f2:runFoot(t,w.step,w.lift),w:-t,wa:w.wa??20,bob:b,t})}
 o.swing.forEach((p,i)=>{const t=.1+i*.12;F.push({lean:i<1?-.08:.2,dx:i>0&&i<4?10:-4,dy:i>0&&i<4?12:2,wa:22,bob:0,...p,w:-i/5,t,f1:runFoot(t+.5,w.step,w.lift),f2:runFoot(t,w.step,w.lift)})});
 F.push({lean:.5,dy:26,dx:20,f1:[-150,-30,.9],f2:[30,-14,.4],head:-.3,w:.2,wa:10,bob:-1,fast:1,...o.dash});
 for(let i=0;i<2;i++)F.push({back:1,dy:5+i*3,sw:i?.12:-.12,bob:0,f1:[-46,2,0],f2:[40,2,0],still:1,w:i/2});
 for(let i=0;i<8;i++){const a=Math.sin(i/8*TAU),c=Math.abs(a);F.push({back:1,dy:2-c*7,sw:a,bob:c,w:i/8,f1:[-34,2-Math.max(0,a)*46,.1],f2:[28,2-Math.max(0,-a)*46,.1]})}
 return F}
// K: sheet sizes, poses, and the drawing functions behind, torso, head, helm, hat, itemF (front hand), itemB (other hand), backTorso, backNear, backHead...
function hero(id,K){const F=heroPoses(K.poses),sb=K.sb||[-32,-196],sf=K.sf||[52,-198],arm=K.arm||[17,18,16],al=K.armLength||48,sl=K.sleeve,skin=K.skin||H_SKIN,hk=K.hand||1,neck=K.neck||[15,-225];
 const limbTo=(g,s,h,a,dir,f)=>{limb(g,s,joint(s,h,al,dir),h,arm,sl[0],sl[1]);if(K.cuff)K.cuff(g,h,Math.atan2(h[1]-s[1],h[0]-s[0]),f);if(K.hands!==false)heroHand(g,h[0],h[1],a,K.glove||skin,hk);heroWrist(g,h[0]-5,h[1]-4,a,hk)};
 const front=(g,P)=>{const dx=P.dx||0,dy=P.dy||0,ln=P.lean||0,up=f=>grp(g,0,-105,dx,dy,ln,f),hp=x=>{const q=rot(x,0,ln);return[q[0]+dx,q[1]-108+dy]},A=(P.a||0)*Math.PI/180,B=(P.ba||0)*Math.PI/180,zf=P.zf??K.zf??1,zb=P.zb??K.zb??1;
  const items=z=>{if(K.itemB&&zb===z)at(g,P.b[0],P.b[1],1,()=>{g.rotate(B);K.itemB(g,P)});if(K.itemF&&zf===z)at(g,P.h[0],P.h[1],1,()=>{g.rotate(A);K.itemF(g,P)})};
  up(()=>{if(K.behind)K.behind(g,P);items(0)});
  if(!K.noLegs){heroLeg(g,hp(K.hips?.[0]??-16),P.f1,K.leg);heroLeg(g,hp(K.hips?.[1]??18),P.f2,{...K.leg,...K.leg2})}
  up(()=>{K.torso(g,P);heroChest(g,0,K.plate);items(1);
   limbTo(g,sb,P.b,K.freeB?Math.atan2(P.b[1]-sb[1],P.b[0]-sb[0]):B,P.bl||1,0);items(1.5);limbTo(g,sf,P.h,K.freeF?Math.atan2(P.h[1]-sf[1],P.h[0]-sf[0]):A,P.el||1,1);items(2);
   grp(g,neck[0],neck[1],0,0,P.head||0,()=>{K.head(g,P);heroAmulet(g,0,K.chain||K.plate);gear(g,'helmet',()=>K.helm(g,0));hat(g,()=>K.hat(g,P,0))});items(3);if(K.over)K.over(g,P)})};
 const behind=(g,P)=>{const dy=P.dy||0,sw=P.sw||0,hp=x=>[x,-108+dy],up=f=>grp(g,0,-105,0,dy,sw*.05,f),hl=[(K.backHands?.[0]??[-72,-122])[0],(K.backHands?.[0]??[-72,-122])[1]+sw*9],hr=[(K.backHands?.[1]??[78,-122])[0],(K.backHands?.[1]??[78,-122])[1]-sw*9];
  up(()=>{if(K.backFar)K.backFar(g,P);if(K.itemB&&K.backB!==undefined)at(g,hl[0],hl[1],1,()=>{g.rotate(K.backB*Math.PI/180);K.itemB(g,P)});if(K.itemF&&K.backF!==undefined)at(g,hr[0],hr[1],1,()=>{g.rotate(K.backF*Math.PI/180);K.itemF(g,P)})});
  if(!K.noLegs){heroLeg(g,hp(-18),P.f1,K.leg);heroLeg(g,hp(18),P.f2,{...K.leg,...K.leg2})}
  up(()=>{K.backTorso(g,P);heroChest(g,1,K.plate);if(!K.noBackArms){limbTo(g,[sb[0]-8,sb[1]],hl,.4,1,0);limbTo(g,[sf[0]-4,sf[1]],hr,-.4,-1,1)}if(K.backNear)K.backNear(g,P);
   grp(g,4,-225,0,0,sw*.04,()=>{K.backHead(g,P);heroAmulet(g,1,K.chain||K.plate);gear(g,'helmet',()=>K.helm(g,1));hat(g,()=>K.hat(g,P,1))})})};
 creature(id,{w:800,h:670,foot:[400,600],upm:200,ppm:90,frames:28,seed:311,hat:true,gear:H_SLOTS,shadow:[1.15,.6],clips:H_CLIPS,...K.sheet,draw:(g,i)=>F[i].back?behind(g,F[i]):front(g,F[i])})}
// steel helmet with an open face; crest: wings, horns, fin, crown, spike
function heroHelm(g,b,crest){const P=(d,o={})=>S(g,d,H_STEEL,H_STEEL_SHADE,{lw:5,sh:[-6,-8],...o}),C=(d,o={})=>S(g,d,ACCENT,ACCENT_SHADE,{lw:5,sh:[-6,-8],...o});
 if(crest==='horns'){P('M-50,-318 C-92,-316 -118,-346 -116,-398 C-98,-372 -76,-362 -40,-360 Z');P('M84,-318 C126,-316 150,-346 148,-398 C130,-372 108,-362 74,-360 Z')}
 if(crest==='fin')C('M-40,-340 C-50,-396 0,-432 58,-430 C48,-410 60,-390 84,-370 C70,-350 30,-344 -40,-340 Z');
 if(crest==='spike')P('M-14,-356 C0,-384 10,-420 12,-462 C24,-424 38,-384 54,-356 Z');
 if(crest==='crown')P('M-50,-330 L-64,-392 L-30,-366 L-12,-418 L16,-374 L46,-420 L62,-366 L98,-392 L88,-328 Z');
 P('M-54,-268 C-68,-332 -32,-368 20,-368 C76,-368 102,-324 94,-262 L76,-254 C74,-288 50,-302 20,-302 C-10,-302 -28,-292 -30,-246 L-50,-242 Z',{lw:6.5,sh:[-14,-10]});
 if(b)P('M-52,-300 C-20,-306 60,-306 94,-300 C98,-268 92,-246 82,-236 C40,-226 -8,-226 -42,-236 C-52,-250 -56,-276 -52,-300 Z',{sh:[-12,-8]});
 line(g,'M-52,-302 C-24,-322 64,-322 92,-302',9,{c:TRIM,taper:0});
 if(crest==='wings'){C('M-34,-318 C-62,-330 -96,-362 -104,-404 C-74,-392 -40,-376 -18,-342 Z');line(g,'M-40,-330 C-60,-346 -76,-364 -86,-384',3)}
 if(!b)S(g,'M4,-330 L22,-354 L40,-330 L22,-308 Z',ACCENT,ACCENT_SHADE,{lw:4,sh:[-4,-5]})}
// waves a hanging or flying piece of cloth: still it droops, running it flies
const heroWave=(P,y0,droop,reach=340)=>{const th=-droop*Math.PI/180;DEF=(x,y)=>{let[u,v]=rot(x,y-y0,x<0?th*Math.min(1,-x/70):0);const k=Math.max(0,-x/reach);return[u+Math.cos(P.w*TAU+x*.02)*(P.wa||10)*.3*k,v+y0+Math.sin(P.w*TAU+x*.022)*(P.wa||10)*k]}};
