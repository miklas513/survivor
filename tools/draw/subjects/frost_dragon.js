// Der Frostdrache: an icebreaker ship as a dragon, the figurehead is the head
const H='#4d5f9c',Hs='#2f3568',RD='#c9584c',Rs='#803656',G='#d5b074',Gs='#8a6070',SAIL='#dfe9f5',SAILs='#98aed6';
const mix=(a,b,t)=>a+(b-a)*t;
function head(g,x,y,a,jaw,breath){g.save();g.translate(x,y);g.rotate(a);
 // horns
 S(g,'M-34,-44 C-70,-60 -104,-92 -112,-140 C-84,-112 -48,-100 -8,-58 Z',SAIL,SAILs,{lw:6,sh:[-8,-10]});
 // lower jaw
 g.save();g.translate(-10,12);g.rotate(jaw);g.translate(10,-12);S(g,'M-36,8 C10,24 80,26 132,18 C146,24 142,42 126,48 C70,66 0,62 -38,40 Z',G,Gs,{lw:6.5,sh:[-10,-12]});fhTeeth(g,[22,24],[124,22],5,-24,{lw:3.6,c:FH.ice,s:FH.ices});fhIcicles(g,[[6,56,34,9],[36,58,52,11],[70,54,38,9]],{lw:4});g.restore();
 if(breath>0){for(const[q,l,w,c,z]of[[-.16,250,62,'#a9c8ee','#7ea0d6'],[.2,230,58,'#c9def5','#9cb8e2'],[.02,290,46,'#f4fbff','#b9d3f0']]){g.save();g.translate(96,18);g.rotate(q);S(g,`M0,-8 C${l*.3},${-w*.5} ${l*.6},${-w} ${l},${-w*.8} L${l*.86},${-w*.35} L${l*1.08},${-w*.1} L${l*.88},${w*.2} L${l*.98},${w*.7} C${l*.6},${w*.9} ${l*.3},${w*.4} 0,10 Z`,c,z,{lw:4.6,sh:[-6,-14],ang:0});g.restore()}}
 // skull
 S(g,'M-64,20 C-76,-26 -46,-66 6,-66 C34,-62 52,-46 66,-34 C96,-36 138,-34 156,-16 C164,0 158,16 146,20 C100,18 40,30 0,24 C-24,36 -50,36 -64,20 Z',G,Gs,{lw:7,sh:[-14,-18],in(h){for(const[x,y]of[[-44,-20],[-20,-36],[86,-20],[110,-18]])line(h,`M${x},${y} q14,-8 30,-2`,3.4,{c:Gs})}});
 fhTeeth(g,[56,18],[148,16],5,26,{lw:3.6,c:FH.ice,s:FH.ices,salt:4});
 S(g,fhBlob([[130,-26],[144,-32],[154,-22],[144,-14]]),FH.dark,null,{lw:3});
 fhEye(g,22,-28,15,{lid:1.3,lw:10});
 S(g,'M-40,-54 C-16,-92 34,-100 64,-76 C40,-78 10,-72 -8,-46 Z',RD,Rs,{lw:5.5,sh:[-6,-8]});
 S(g,'M-40,-20 C-60,-16 -92,-26 -112,-52 C-106,-16 -84,18 -48,20 Z',RD,Rs,{lw:5.5,sh:[-6,-10]});g.restore()}
function wing(g,x,y,lift,c,s,k){g.save();g.translate(x,y);g.rotate(-.74+lift*.86);g.scale(k,k);const f=(1-lift)*40;
 S(g,`M0,0 C-30,-110 -90,-190 -190,-236 C-196,-180 -210,-140 -250,-110 L${-214+f*.3},-96 L${-232+f},-40 L${-176+f*.5},-44 L${-170+f},16 L-112,-14 L-84,40 L-40,18 Z`,c,s,{lw:6.5,sh:[-18,-18],in(h){for(const d of['M-6,-10 C-70,-70 -150,-110 -226,-112','M-4,-4 C-70,-40 -130,-50 -200,-44','M-4,4 C-50,-10 -90,-10 -140,8'])line(h,d,4,{c:s,taper:0});S(h,'M-150,-130 L-112,-142 L-102,-106 L-140,-94 Z','#c9a9d8','#8d72ac',{lw:3.4})}});
 fhTube(g,'M6,6 C-24,-104 -86,-188 -194,-244',17,FH.wood,FH.woods);g.restore()}
function dragon(g,P){const{t}=P,leg=(hx,ph,c,s,near)=>{const f=P.feet?P.feet[hx<0?(near?0:1):(near?2:3)]:runFoot(t+ph,150,50),fx=hx+f[0]+(hx<0?-10:16),fy=f[1];const hp=P.hip(hx),an=[fx,fy-44],k=joint(hp,an,92,hx<0?1:-1);
  limb(g,hp,k,an,[48,36,24],c,s,{lw:6});S(g,fhBlob([[k[0]-20,k[1]-14],[k[0]+2,k[1]-26],[k[0]+24,k[1]-8],[k[0]+18,k[1]+18],[k[0]-10,k[1]+22]]),FH.brass,FH.brasss,{lw:5});
  g.save();g.translate(fx,fy);g.rotate((f[2]||0)*.5);S(g,'M-34,-58 L30,-60 C44,-34 74,-24 78,2 L-46,4 C-52,-20 -44,-42 -34,-58 Z',FH.steel,FH.steels,{lw:6,sh:[-10,-10]});for(const x of[18,46,74])S(g,`M${x-14},-18 C${x},-26 ${x+10},-14 ${x+16},8 L${x-16},6 Z`,FH.ice,FH.ices,{lw:4.4});g.restore()};
 const turn=f=>grp(g,-60,-190,P.x,P.y,P.rot,f);
 P.hip=hx=>{const[a,b]=rot(hx+60,-210+190,P.rot);return[a-60+P.x,b-190+P.y]};
 turn(()=>wing(g,10,-360,P.wing,SAILs,'#6f83b8',.92));
 leg(-118,.55,Hs,'#1f2350',false);leg(118,.05,Hs,'#1f2350',false);
 turn(()=>{
  // tail with the ship's screw
  const u=P.tail;fhTube(g,[[-170,-270],[-250,-236+u*.3],[-312,-262+u],[-352,-318+u*1.6]],38,H,Hs,{rings:30});
  g.save();g.translate(-356,-326+u*1.6);g.rotate(P.spin);for(const a of[0,2.1,4.2]){g.save();g.rotate(a);S(g,'M-8,-4 C-30,-30 -26,-64 4,-72 C28,-60 26,-26 8,-4 Z',FH.brass,FH.brasss,{lw:5.5,sh:[-7,-7]});g.restore()}S(g,fhBlob([[-13,0],[0,-13],[13,0],[0,13]]),FH.steel,FH.steels,{lw:5});g.restore();
  // funnel
  S(g,'M-118,-330 L-130,-448 L-62,-456 L-50,-334 Z',RD,Rs,{lw:6,sh:[-14,-6],in(h){S(h,'M-140,-418 L-50,-428 L-46,-400 L-136,-390 Z','#f4ecdd',FH.creams,{lw:0})}});S(g,'M-138,-444 L-56,-454 L-54,-470 L-136,-462 Z',FH.dark,null,{lw:5});
  for(let k=0;k<3;k++){const d=(P.smoke+k/3)%1,x=-98-d*110*P.steam,y=-484-d*70,r=(14+d*24)*P.steam;S(g,fhBlob([[x-r,y],[x-r*.3,y-r*.9],[x+r,y-r*.4],[x+r*.8,y+r*.6],[x-r*.2,y+r*.8]]),'#f7fbff','#a9bfe4',{lw:4.4,sh:[-7,-7]})}
  // wheelhouse
  S(g,'M-40,-330 L-38,-410 L58,-416 L70,-338 Z',FH.cream,FH.creams,{lw:6,sh:[-12,-8]});for(const x of[-22,14])S(g,`M${x},-394 L${x+26},-396 L${x+30},-366 L${x+2},-364 Z`,'#3a3470',null,{lw:4.4});S(g,'M-50,-408 L72,-418 L76,-432 L-50,-424 Z',H,Hs,{lw:5});fhSnow(g,[[-52,-424],[-30,-444],[10,-448],[50,-452],[76,-432],[46,-428],[14,-432],[-18,-424]],{lw:4.4});
  // hull
  S(g,'M-214,-352 C-120,-322 20,-318 120,-352 C156,-366 184,-384 214,-396 C206,-318 176,-226 118,-162 C40,-148 -80,-150 -150,-170 C-196,-214 -216,-286 -214,-352 Z',H,Hs,{lw:8,sh:[-26,-30],in(h){S(h,'M-230,-246 C-120,-222 60,-220 220,-262 L200,-120 L-200,-120 Z',RD,Rs,{lw:0,sh:[-20,-20]});line(h,'M-226,-250 C-120,-226 60,-224 216,-266',12,{c:'#f4ecdd',taper:0,heavy:0});line(h,'M-216,-300 C-110,-274 50,-272 206,-318',3.6);line(h,'M-180,-196 C-90,-180 50,-178 150,-204',3.6,{c:Rs});for(const x of[-120,10,100])line(h,`M${x},-330 L${x+6},-276`,3.4)}});
  for(const[x,y]of[[-150,-292],[-88,-282],[-26,-278],[36,-280]]){S(g,fhBlob([[x-17,y],[x,y-17],[x+17,y],[x,y+17]]),FH.brass,FH.brasss,{lw:4.6});g.fillStyle='#ffb35c';g.beginPath();g.ellipse(x,y,9,9.5,0,0,7);g.fill()}
  // rail, snow and icicles
  S(g,'M-226,-364 C-120,-336 20,-332 120,-366 C160,-380 190,-400 222,-412 L220,-388 C184,-372 156,-354 122,-342 C20,-308 -120,-312 -220,-340 Z',FH.wood,FH.woods,{lw:6,sh:[-5,-9]});
  fhSnow(g,[[-224,-364],[-196,-376],[-150,-360],[-120,-358],[-136,-346],[-170,-344],[-200,-346]],{lw:4});
  fhIcicles(g,[[-196,-332,54,12],[-164,-326,34,9],[-60,-312,40,10],[74,-322,46,11],[150,-346,66,13],[178,-360,40,9]],{lw:4.2});
  // neck of planks and the head
  const[hx,hy]=P.head,nx=150,ny=-366;fhTube(g,[[nx,ny+16],[nx+P.neck[0],ny+P.neck[1]],[hx-P.neck[2],hy+P.neck[3]],[hx-20,hy]],62,G,Gs,{rings:30,lw:5,rw:3.4});
  head(g,hx,hy,P.hr,P.jaw,P.breath||0);
  S(g,'M104,-350 C128,-396 168,-420 214,-414 C222,-396 222,-378 214,-360 C184,-340 140,-334 104,-350 Z',FH.steel,FH.steels,{lw:6,sh:[-10,-10]});fhRivets(g,[[126,-366],[156,-392],[196,-400],[200,-370],[160,-352]],4);
 });
 leg(-118,.05,H,Hs,true);leg(118,.55,H,Hs,true);
 turn(()=>wing(g,-64,-340,P.wing,SAIL,SAILs,1.02));
 if(P.extra)P.extra(g)}
const still=[[0,0,0],[20,0,0],[0,0,0],[14,0,0]];
const base={x:0,y:0,rot:0,wing:.35,tail:0,spin:.3,smoke:.1,steam:1,head:[252,-520],neck:[74,-44,58,60],hr:.05,jaw:.12,t:0};
const pose=i=>{if(i<8){const t=i/8,a=Math.sin(t*TAU),c=Math.cos(t*TAU);return{...base,t,y:-9*Math.abs(Math.sin(t*TAU)),rot:a*.025,wing:.35+.16*c,tail:a*18,spin:t*TAU/3*2,smoke:t,head:[252+c*10,-520+a*10],hr:.05+c*.05,jaw:.12+.06*a}}
 return{...base,...[
 // blow: rears the head, holds, hammers it down
 {feet:still,rot:-.05,wing:.6,head:[196,-560],neck:[56,-70,40,40],hr:-.3,jaw:.2,tail:-14},
 {feet:still,rot:-.12,x:-22,wing:1,head:[118,-590],neck:[74,-110,-10,40],hr:-.55,jaw:.6,tail:-30,smoke:.4},
 {feet:still,rot:.13,x:30,y:8,wing:.15,head:[326,-238],neck:[110,-10,40,-60],hr:.5,jaw:.55,tail:40,smoke:.6,extra:g=>{for(const[x,y,a,l]of[[330,-4,-.7,84],[372,-10,-.2,110],[414,-4,.35,92],[440,2,.9,60]]){g.save();g.translate(x,y);g.rotate(a);fhShard(g,[[-18,6],[-8,-l*.7],[4,-l],[16,-l*.55],[20,6]],{lw:5});g.restore()}}},
 {feet:still,rot:.05,x:10,wing:.3,head:[300,-420],neck:[100,-30,50,40],hr:.25,jaw:.2,tail:16},
 // charge: lowers the bow, steams, shoots forward
 {feet:still,rot:.05,x:-16,y:16,wing:.2,head:[268,-430],neck:[90,-20,60,40],hr:.2,jaw:.1,steam:1.3,smoke:.2},
 {feet:[[-26,0,0],[-6,0,0],[-26,0,0],[-10,0,0]],rot:.13,x:-44,y:34,wing:0,head:[280,-330],neck:[96,0,56,0],hr:.22,jaw:.05,tail:-34,steam:1.8,smoke:.35},
 {feet:[[-70,-6,.9],[-30,-14,.8],[66,-26,-.4],[96,-14,-.4]],rot:.06,x:34,y:6,wing:0,head:[322,-360],neck:[104,10,60,0],hr:-.02,jaw:.5,tail:6,steam:1.6,smoke:.7,extra:g=>{for(const[y,l]of[[-420,120],[-330,160],[-120,140],[-60,100]])line(g,`M${-250},${y} L${-250-l},${y+6}`,9,{c:'#a9c4ec'})}},
 {feet:still,rot:0,x:14,y:8,wing:.3,head:[276,-470],hr:.05,jaw:.2},
 // cast: stands up on the hind legs and roars
 {feet:[[0,0,0],[20,0,0],[10,-26,-.2],[30,-18,-.2]],rot:-.12,wing:.7,head:[228,-540],hr:-.2,jaw:.2},
 {feet:[[0,0,0],[24,0,0],[16,-110,-.5],[46,-84,-.5]],rot:-.3,x:-10,wing:1.1,head:[206,-560],neck:[60,-70,40,60],hr:-.1,jaw:.1,tail:30,smoke:.3},
 {feet:[[0,0,0],[24,0,0],[20,-124,-.6],[50,-96,-.6]],rot:-.33,x:0,wing:1.35,head:[236,-560],neck:[70,-70,50,60],hr:.05,jaw:.7,breath:1,tail:44,smoke:.6,steam:1.5},
 {feet:[[0,0,0],[20,0,0],[8,-36,-.2],[28,-26,-.2]],rot:-.13,wing:.7,head:[246,-530],hr:0,jaw:.3,tail:10}][i-8]}};
creature('frost_dragon',{w:1240,h:1000,foot:[590,920],upm:140,ppm:64,frames:20,clips:{walk:[0,8],blow:[8,4],charge:[12,4],cast:[16,4]},seed:861,lw:1.3,shadow:[4.2,1.7],draw:(g,i)=>dragon(g,pose(i))});
