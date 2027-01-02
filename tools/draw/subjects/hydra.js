// Die Schlauchhydra: pump ship in rubber boots with five hose heads
const T='#5f8f8a',Ts='#35566f';const HOSE=[['#8d6a9c','#55406f'],['#6f9a58','#456650'],['#c98a4a','#804f55'],['#8d6a9c','#55406f'],['#6f9a58','#456650']];
// five heads: x, y, angle, open; the order is from the back to the front
const REST=[[-210,-470,-.25,.15],[-96,-590,-.1,.25],[62,-628,0,.15],[196,-520,.05,.3],[262,-352,.12,.2]];
const ROOT=[[-150,-262],[-86,-290],[8,-300],[92,-290],[160,-262]];
function pump(g,P){const{t}=P,leg=(hx,ph,c,s,near)=>{const f=P.feet?P.feet[hx<0?(near?0:1):(near?2:3)]:runFoot(t+ph,120,42),[a,b]=rot(hx,-120+100,P.rot),hp=[a+P.x,b-100+P.y],x=hx+f[0]+8,y=f[1];limb(g,hp,joint(hp,[x,y-50],46,-1),[x,y-46],[36,30,26],c,s,{lw:5.6});g.save();g.translate(x,y);g.rotate((f[2]||0)*.6);S(g,'M-38,-76 L34,-78 C34,-46 84,-44 92,-12 C94,0 88,8 80,8 L-42,8 C-48,-20 -40,-46 -38,-76 Z',near?'#e2b344':'#b18042',near?'#a8704a':'#74504a',{lw:6.4,sh:[-11,-11]});line(g,'M-42,1 C0,-3 50,1 88,-2',8,{c:FH.dark,taper:0});line(g,'M-39,-60 C-14,-54 10,-56 35,-62',4);g.restore()};
 const turn=f=>grp(g,0,-100,P.x,P.y,P.rot,f);
 const head=k=>{const[x,y,a,o]=P.heads[k],[rx,ry]=ROOT[k],[c,s]=HOSE[k],dx=x-rx,dy=y-ry,bow=P.bow||1,cx=x-Math.cos(a)*92,cy=y-Math.sin(a)*92;fhTube(g,[[rx,ry+30],[rx+dx*.1-46*bow*(k<2?1.3:.6),ry+dy*.42],[cx-10,cy+(dy<-120?46:16)],[x-24*Math.cos(a),y-24*Math.sin(a)]],46,c,s,{rings:34,lw:5,rw:3.6});
  S(g,fhBlob([[rx-32,ry+26],[rx-26,ry-2],[rx+26,ry-4],[rx+34,ry+24],[rx,ry+36]]),SW.brass,SW.brasss,{lw:5.5,sh:[-7,-8]});swNozzle(g,x,y,a,o,1.18,{valve:k%2==0,spit:P.spit,c:k%2?SW.brass:'#b9c1cf',s:k%2?SW.brasss:'#6b6f98'})};
 leg(-92,.5,T,Ts,false);leg(112,0,T,Ts,false);
 turn(()=>{head(1);head(2);
  // boiler and fly wheel on deck
  S(g,'M-128,-280 L-126,-356 C-116,-388 -40,-390 -28,-358 L-24,-282 Z',SW.rust,SW.rusts,{lw:6.4,sh:[-16,-10]});line(g,'M-128,-330 C-96,-320 -56,-320 -26,-332',4);fhRivets(g,[[-112,-318],[-76,-312],[-42,-318]],4);
  S(g,fhBlob([[-92,-358],[-72,-374],[-54,-356],[-72,-340]]),'#f4ecdd',FH.creams,{lw:4.6});line(g,'M-73,-357 L-62,-366',4);
  for(const[k,x]of[[0,-112],[1,-106]]){const d=(t+k*.5)%1;S(g,fhBlob([[x-d*40-12-d*9,-400-d*50],[x-d*40,-413-d*56],[x-d*40+13+d*8,-400-d*52],[x-d*40,-390-d*44]]),'#eef2dc','#a9b590',{lw:4})}
  g.save();g.translate(64,-318);g.rotate(P.spin);fhTube(g,fhBlob([[0,-56],[40,-40],[56,0],[40,40],[0,56],[-40,40],[-56,0],[-40,-40]]),12,FH.red,FH.reds,{lw:4.4});for(const a of[0,1.05,2.1]){g.save();g.rotate(a);line(g,'M-50,0 L50,0',11,{taper:0,heavy:0});line(g,'M-50,0 L50,0',5,{taper:0,heavy:0,c:FH.red});g.restore()}S(g,fhBlob([[-13,0],[0,-13],[13,0],[0,13]]),FH.steel,FH.steels,{lw:4.6});g.restore();
  // hull: round tub
  S(g,'M-232,-292 C-120,-262 110,-262 236,-304 C240,-232 214,-156 158,-112 C70,-86 -90,-84 -166,-112 C-214,-150 -238,-222 -232,-292 Z',T,Ts,{lw:8,sh:[-32,-28],in(h){S(h,'M-250,-196 C-120,-168 110,-168 250,-206 L230,-60 L-230,-60 Z',SW.plum,SW.plums,{lw:0,sh:[-26,-20]});line(h,'M-246,-200 C-120,-172 110,-172 244,-210',11,{c:SW.rag,taper:0,heavy:0});line(h,'M-236,-252 C-120,-224 110,-224 236,-264',4);for(const x of[-150,-50,60,150])line(h,`M${x},-284 L${x+4},-198`,4)}});
  S(g,'M104,-246 L170,-254 L176,-204 L112,-194 Z',SW.rust,SW.rusts,{lw:5,sh:[-7,-7]});fhRivets(g,[[116,-236],[160,-242],[164,-212],[122,-206]],4);
  S(g,'M-60,-242 L-58,-212 L30,-212 L30,-242 C10,-236 -34,-236 -60,-242 Z',SW.rag,SW.rags,{lw:4.4});for(const x of[-42,-22,-2,16])line(g,`M${x},-236 L${x+2},-216`,4.6);
  S(g,'M-246,-308 C-120,-272 110,-272 248,-320 L246,-290 C120,-244 -120,-244 -244,-280 Z',SW.wood,SW.woods,{lw:6.4,sh:[-6,-10]});
  swMoss(g,[[-240,-290],[-200,-284],[-150,-272],[-110,-268],[-140,-258],[-190,-262],[-226,-270]],{len:34,gap:22,lw:5});swMoss(g,[[60,-264],[110,-270],[150,-280],[130,-262],[90,-252]],{len:30,gap:20,lw:5,salt:7})});
 leg(-120,0,T,Ts,true);leg(96,.5,T,Ts,true);
 turn(()=>{head(0);head(3);head(4);if(P.extra)P.extra(g)})}
const still=[[0,0,0],[22,0,0],[0,0,0],[16,0,0]];
const near=(f)=>REST.map((h,k)=>f(h,k));
const pose=i=>{if(i<8){const t=i/8,a=Math.sin(t*TAU);return{t,x:0,y:-8*Math.abs(a),rot:a*.03,spin:t*TAU/3,heads:near(([x,y,r,o],k)=>{const p=t*TAU+k*1.3;return[x+Math.cos(p)*12,y+Math.sin(p)*13,r+Math.sin(p)*.09,Math.max(.05,o+.16*Math.sin(p*2))]})}}
 const B={t:0,x:0,y:0,rot:0,spin:.2,feet:still};return{...B,...[
 {rot:-.05,x:-8,heads:near(([x,y,r,o],k)=>[x-34,y+6,r-.2,.1])},
 {rot:-.12,x:-20,bow:1.7,spin:.6,heads:near(([x,y,r,o],k)=>[x-84+k*6,y+(k==4?-40:26),r-.45,.05])},
 {rot:.1,x:26,y:6,spin:1,spit:true,heads:[[-130,-470,-.22,.8],[0,-560,-.12,.8],[140,-580,.02,.8],[262,-470,.1,.8],[300,-330,.3,.8]]},
 {rot:.03,x:10,spin:1.3,heads:near(([x,y,r,o],k)=>[x+30,y+20,r+.1,.3])},
 {y:10,x:-12,rot:.03,heads:near(([x,y,r,o],k)=>[x-10,y+50,r+.05,.1])},
 {y:20,x:-36,rot:.11,spin:.7,feet:[[-24,0,0],[0,0,0],[-22,0,0],[-4,0,0]],bow:1.5,heads:[[-160,-400,.25,0],[-50,-470,.28,0],[92,-478,.3,0],[206,-400,.34,0],[246,-300,.3,0]]},
 {x:32,y:4,rot:.06,spin:1.5,feet:[[-66,-6,.9],[-30,-14,.8],[56,-26,-.4],[84,-14,-.4]],bow:.3,heads:[[-100,-410,.02,.7],[30,-480,.02,.7],[180,-470,.04,.75],[300,-400,.05,.7],[330,-290,.1,.7]],extra:g=>{for(const[y,l]of[[-400,110],[-330,150],[-150,140],[-90,90]])line(g,`M-262,${y} L${-262-l},${y+5}`,9,{c:'#8fae5a'})}},
 {x:14,y:4,heads:near(([x,y,r,o],k)=>[x+20,y+40,r+.08,.25])},
 {y:6,heads:near(([x,y,r,o],k)=>[x*.9,y+30,r-.4,.1])},
 {y:16,spin:.7,bow:1.3,heads:[[-180,-420,-1.0,0],[-92,-500,-1.05,0],[16,-520,-1.1,0],[124,-490,-1.05,0],[204,-400,-.9,0]]},
 {y:-4,spin:1.2,bow:.5,spit:true,heads:[[-262,-470,-1.9,.9],[-130,-560,-1.7,.9],[14,-590,-1.55,.9],[154,-556,-1.35,.9],[276,-460,-1.1,.9]]},
 {y:0,heads:near(([x,y,r,o],k)=>[x,y-6,r-.35,.3])}][i-8]}};
creature('hydra',{w:1280,h:1060,foot:[610,970],upm:146,ppm:64,frames:20,clips:{walk:[0,8],blow:[8,4],charge:[12,4],cast:[16,4]},seed:971,lw:1.3,shadow:[3.9,1.7],draw:(g,i)=>pump(g,pose(i))});
