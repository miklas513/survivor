// Four-legged companions. K: colours, back/front hip, leg length, body, head, tail, extras
function petRunner(g,P,K){const far=[K.cs,K.css],near=[K.c,K.cs],L=K.leg||74;
 const leg=(hip,f,c,dir,peg)=>{const a=[hip[0],hip[1]+P.dy],b=[hip[0]+f[0],f[1]-12];
  if(peg){S(g,`M${a[0]-13},${a[1]-6} L${a[0]+14},${a[1]-8} L${a[0]+10},${a[1]+26} L${a[0]-9},${a[1]+26} Z`,K.c,K.cs,{lw:4.6});const ang=Math.atan2(b[1]+14-a[1]-20,b[0]-a[0]);at(g,a[0],a[1]+18,1,()=>{g.rotate(ang);const l=Math.hypot(b[0]-a[0],b[1]-a[1]-4);S(g,`M-2,-10 L${l},-7 L${l+2},8 L-2,11 Z`,'#b98a5c','#6d4a5a',{lw:4.4,sh:[0,-6]});line(g,'M6,-10 L8,10',6,{c:PAPER,taper:0})});return}
  limb(g,a,joint(a,b,L*.55,dir),b,[K.w*1.25,K.w,K.w*.8],c[0],c[1]);at(g,b[0],b[1],1,()=>{g.rotate(f[2]*.6);S(g,`M${-K.w*.9},-7 C-4,-13 ${K.w},-12 ${K.w*1.7},-1 C${K.w*1.9},8 ${K.w},13 2,13 L${-K.w*.9},13 Z`,K.paw||c[0],K.paws||c[1],{lw:4.2,sh:[-3,-5]})})};
 const B=K.back,F=K.front,up=f=>grp(g,0,-90,0,P.dy,P.rot,f);
 leg([B[0]+20,B[1]],P.f[0],far,1);leg([F[0]+18,F[1]],P.f[1],far,-1);
 up(()=>K.tail(g,P));up(()=>K.body(g,P));
 leg(B,P.f[2],near,1);leg(F,P.f[3],near,-1,K.peg);
 up(()=>{if(K.extra)K.extra(g,P);grp(g,F[0]+10,F[1]-34,0,0,P.head,()=>K.head(g,P))})}
function petPoses(step,lift){const F=[];for(let i=0;i<4;i++){const s=Math.sin(i/4*TAU);F.push({w:i/4,dy:s*2.5,rot:0,head:s*.035,still:1,f:[[-6,2,0],[8,2,0],[-4,8,0],[4,8,0]]})}
 for(let i=0;i<8;i++){const t=i/8,a=Math.cos(t*TAU);F.push({w:t,dy:-4-Math.abs(Math.sin(t*TAU))*12,rot:a*.07,head:-a*.09,f:[runFoot(t+.12,step,lift),runFoot(t+.6,step,lift),runFoot(t,step,lift),runFoot(t+.5,step,lift)]})}return F}
const PET_CLIPS={stand:[0,4],walk:[4,8]};
