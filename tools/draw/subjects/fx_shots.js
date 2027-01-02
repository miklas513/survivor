// Everything the hero throws. Drawn flying to the right; the foot is the middle of the hit ball. 200 units = 1 m.
{const MAGIC=[[CY,5]],ULTRA=[[CY,5],[GOLD,8]];
const shot200=(id,w,h,foot,draw,o={})=>shot(id,{w,h,foot,upm:200,ppm:84,frames:3,fps:10,turns:true,lw:1.5,draw,...o});
const splinter=(g,i,k=1)=>{g.save();g.scale(k,k);
 fxStroke(g,`M6,0 C-60,${[8,-8,0][i]} -120,${[-10,10,2][i]} -214,${[4,-6,8][i]}`,66,[CY,CYS],{tail:.7});fxStroke(g,`M0,2 C-60,${[4,-4,6][i]} -100,0 -150,2`,26,[CYL,CYL],{tail:.6});
 S(g,'M-26,-56 C34,-62 70,-30 68,4 C66,42 26,64 -28,56 L-14,40 L-22,30 C2,24 14,12 12,-2 C10,-22 -6,-36 -26,-40 L-16,-48 Z','#f2feff','#7ccfe8',{lw:6,sh:[-10,-9]});line(g,'M44,-26 C54,-12 54,8 46,22',3.4,{c:CYS});line(g,'M28,40 L18,30',3);g.restore()};
shot200('magic_bolt',350,170,[250,85],(g,i)=>fxRim(g,MAGIC,h=>splinter(h,i)));
shot200('arcane_comet',500,260,[360,130],(g,i)=>fxRim(g,ULTRA,h=>{splinter(h,i,1.45);S(h,star4(34,-4,36,.15+i*.08),GOLD,GOLDS,{lw:5,sh:[-5,-5]})}));
const ball=(g,i,k=1)=>{g.save();g.scale(k,k);const t=i/3;
 S(g,fxTongue(8,0,190,62,t),'#f2405a','#b02452',{lw:5.5,sh:[-4,-14]});S(g,fxTongue(8,2,138,42,t+.3),'#ff9a5c',null,{lw:0});S(g,fxTongue(8,4,92,26,t+.6),'#ffe9a8',null,{lw:0});
 S(g,'M-44,-30 C-26,-60 30,-62 50,-28 C66,4 46,52 4,56 C-38,56 -62,12 -44,-30 Z','#4a4f74','#2b2f52',{lw:6.5,sh:[-14,-12]});
 S(g,'M-16,-20 L8,-34 L30,-14 L24,14 L34,24 L6,36 L-20,20 L-12,2 Z',CY,CYS,{lw:4,sh:[-5,-6]});S(g,'M-2,-12 L12,-16 L18,0 L8,14 L-4,10 Z','#f4ffff',null,{lw:0});
 line(g,'M-34,-22 C-24,-38 -8,-46 6,-46',4,{c:'#8c93bd'});line(g,'M34,24 L46,34',3.4);line(g,'M-16,-20 L-28,-28',3.4);g.restore()};
shot200('fireball',330,170,[230,85],(g,i)=>fxRim(g,MAGIC,h=>ball(h,i)));
shot200('inferno_fireball',490,260,[340,130],(g,i)=>fxRim(g,ULTRA,h=>ball(h,i,1.5)));
const bone=(g,i,k=1)=>{g.save();g.scale(k,k);fxStroke(g,`M-20,0 C-70,${[6,-6,0][i]} -120,0 -176,${[-5,5,0][i]}`,30,[CY,CYS],{tail:.8});
 const B='#f7efd8',Bs='#b9a5b4';
 S(g,'M-98,-4 L-126,-30 L-116,-2 L-128,26 L-96,6 Z',B,Bs,{lw:5});
 line(g,'M-100,0 L24,0',11,{c:INK,taper:0});line(g,'M-100,0 L24,0',6,{c:B,taper:0});
 for(const[x,l]of[[-72,24],[-48,31],[-24,35]]){for(const s of[-1,1]){line(g,`M${x+12},0 Q${x+4},${s*l*.5} ${x-12},${s*l}`,9.5,{c:INK});line(g,`M${x+12},0 Q${x+4},${s*l*.5} ${x-10},${s*(l-3)}`,5,{c:B})}}
 S(g,'M-4,-30 C30,-34 66,-18 112,2 C70,22 30,32 -4,28 L8,12 L-8,0 L8,-12 Z',B,Bs,{lw:5.5,sh:[-4,-12]});S(g,'M16,-14 L30,-16 L32,-3 L19,-2 Z',INK,null,{lw:0});line(g,'M40,8 L96,3',3);line(g,'M52,4 L54,12',2.6);line(g,'M66,3 L68,10',2.6);g.restore()};
shot200('dagger',330,110,[190,55],(g,i)=>fxRim(g,MAGIC,h=>bone(h,i)));
shot200('phantom_dagger',490,170,[290,85],(g,i)=>fxRim(g,ULTRA,h=>bone(h,i,1.45)));
const needle=(g,i,k=1,a='#e6fbff',b='#7fc4ea',c=CY,d=CYS)=>{g.save();g.scale(k,k);fxStroke(g,`M-40,0 C-80,${[5,-5,1][i]} -130,0 -190,${[-4,5,0][i]}`,34,[c,d],{tail:.85});
 S(g,'M-96,6 L-70,-20 L-20,-28 L52,-17 L124,4 L40,20 L-34,26 Z',a,b,{lw:5.5,sh:[-2,-13]});line(g,'M-62,-2 L24,-6 L112,3',3.2,{c:d});line(g,'M-20,-26 L-6,-5 L-30,24',2.8,{c:d});S(g,'M-60,-30 L-34,-50 L-18,-28 Z',a,b,{lw:4.5});S(g,'M-66,22 L-52,42 L-26,26 Z',a,b,{lw:4.5});line(g,'M0,-19 L30,-15',4.4,{c:'#ffffff'});g.restore()};
shot200('ice_shard',350,120,[210,62],(g,i)=>fxRim(g,MAGIC,h=>needle(h,i)));
shot200('glacier_shard',540,190,[325,98],(g,i)=>fxRim(g,ULTRA,h=>needle(h,i,1.55)));
shot200('crystal_splinter',350,120,[210,62],(g,i)=>fxRim(g,MAGIC,h=>needle(h,i,1,'#f6dcff','#b77ae6','#d79bff','#8a4fd0')));
// ghost light with teeth
const ghost=(g,i,k=1)=>{g.save();g.scale(k,k);const t=i/3,w=Math.sin(t*TAU)*8;
 S(g,`M10,-62 C-34,-66 -70,-44 -106,${-54+w} C-98,${-34+w} -112,${-20-w} -156,${-18+w} C-122,${-4+w} -126,${14+w} -150,${34-w} C-112,${28+w} -96,46 -58,54 C-20,64 24,66 48,44 C78,16 70,-56 10,-62 Z`,'#8ff5dc','#3aa7b5',{lw:6,sh:[-6,-16]});
 S(g,'M-20,-34 C-4,-50 14,-44 16,-24 C16,-8 -2,-2 -14,-10 C-24,-16 -26,-26 -20,-34 Z',INK,null,{lw:0});S(g,'M34,-36 C48,-44 62,-32 58,-16 C54,-4 38,-4 32,-14 C28,-22 28,-30 34,-36 Z',INK,null,{lw:0});
 for(const[x,y]of[[2,-24],[46,-22]]){g.fillStyle='#f4ffff';g.beginPath();g.ellipse(x,y,6,8,0,0,7);g.fill()}
 S(g,'M-26,8 C0,20 36,20 62,2 C64,30 40,48 12,46 C-10,44 -24,30 -26,8 Z',INK,null,{lw:0});for(const[x,y,q]of[[-16,13,1],[0,18,1],[17,18,1],[34,14,1],[48,8,1],[-6,40,-1],[12,45,-1],[30,42,-1]])S(g,`M${x-7},${y} L${x+7},${y} L${x},${y+q*14} Z`,'#fbf6e2',null,{lw:0});
 line(g,'M-46,-36 C-60,-34 -76,-30 -90,-34',4,{c:'#e4fff6'});g.restore()};
shot200('soul_skull',310,180,[200,92],(g,i)=>fxRim(g,MAGIC,h=>ghost(h,i)));
shot200('legion_skull',470,340,[290,195],(g,i)=>fxRim(g,ULTRA,h=>{ghost(h,i,1.4);S(h,'M-20,-82 L-28,-116 L-2,-100 L16,-126 L32,-100 L58,-110 L50,-78 C28,-86 2,-88 -20,-82 Z',GOLD,GOLDS,{lw:5})}));
// seed with two leaves, rolls through the air
const seed_=(g,i,k=1)=>{g.save();g.scale(k,k);const t=i/3*TAU;
 for(let j=0;j<3;j++){const a=t/3+j*TAU/3;const p=arcPts(104,a,a+1.25,3,4);ink(g,p,17,{taper:1,c:INK});ink(g,p,10.5,{taper:1,c:j?CY:CYL})}
 S(g,'M-40,-44 C-16,-72 34,-66 56,-34 C76,0 52,56 8,66 C-42,66 -74,2 -40,-44 Z','#b9e052','#5f9c4c',{lw:7,sh:[-16,-14]});
 S(g,'M-46,-32 C-26,-58 32,-58 56,-28 C38,-16 20,-26 6,-14 C-8,-28 -28,-16 -46,-32 Z','#a8765c','#6c4560',{lw:5,sh:[-4,-8]});
 S(g,'M4,-54 C-12,-86 -44,-92 -64,-78 C-50,-58 -24,-50 4,-54 Z','#7fd06a','#3f8a5a',{lw:5,sh:[-4,-7]});S(g,'M6,-54 C14,-88 44,-98 66,-86 C58,-62 34,-50 6,-54 Z','#9fe07a','#3f8a5a',{lw:5,sh:[-4,-7]});
 line(g,'M-26,6 C-22,26 -10,40 4,46',6,{c:'#eefcb4'});g.restore()};
shot200('nature_orb',290,290,[145,145],(g,i)=>fxRim(g,MAGIC,h=>seed_(h,i)),{turns:false,spin:-2.2});
shot200('world_orb',560,560,[280,280],(g,i)=>fxRim(g,ULTRA,h=>seed_(h,i,1.95)),{turns:false,spin:-2.2});
shot200('venom_spit',260,140,[175,70],(g,i)=>fxRim(g,MAGIC,h=>{S(h,fxTongue(0,0,140,34,i/3),'#c8e84a','#7f9c2c',{lw:6,sh:[-4,-12]});S(h,'M-26,-36 C0,-52 46,-38 50,-4 C50,34 8,50 -26,38 C-44,24 -44,-20 -26,-36 Z','#c8e84a','#7f9c2c',{lw:6,sh:[-12,-12]});S(h,'M-10,-18 C2,-30 22,-26 26,-10 C26,2 10,8 -4,2 Z','#f6ffc8',null,{lw:0});S(h,'M-68,16 C-62,8 -50,10 -50,20 C-52,28 -66,26 -68,16 Z','#eefcb4',null,{lw:3.5})}));
// half a ship's propeller, whirling flat; motion strokes turn with it
const prop_=(g,i,k=1)=>{g.save();g.scale(k,k);for(const a of[0,Math.PI]){const p=arcPts(112,a+.55,a+2.1,2,3);ink(g,p,26,{taper:1,c:INK});ink(g,p,18,{taper:1,c:CY});ink(g,arcPts(98,a+.9,a+1.9,2,3),7,{taper:1,c:CYL});
  g.save();g.rotate(a);S(g,'M14,-16 C34,-42 74,-58 108,-40 C132,-24 132,8 112,26 C84,40 46,30 14,16 Z','#cdd6ea','#76809f',{lw:7,sh:[-6,-16]});line(g,'M40,-20 C66,-34 90,-30 108,-14',4.4,{c:'#ffffff'});line(g,'M96,24 L84,12 L92,4',3.6);line(g,'M36,12 C52,16 66,18 78,16',3.2);g.restore()}
 S(g,'M-28,-14 C-18,-34 18,-34 28,-12 C34,12 16,32 -4,30 C-28,28 -36,6 -28,-14 Z','#c07a5a','#7a4358',{lw:6.5,sh:[-7,-7]});S(g,'M-9,-7 L7,-10 L11,5 L-3,11 L-13,4 Z',INK,null,{lw:0});g.restore()};
shot200('axe',310,310,[155,155],(g,i)=>fxRim(g,MAGIC,h=>prop_(h,i)),{turns:false,spin:-15});
shot200('giant_axe',520,520,[260,260],(g,i)=>fxRim(g,ULTRA,h=>prop_(h,i,1.72)),{turns:false,spin:-15});
// folded paper star
const paper=(g,i,k=1)=>{g.save();g.scale(k,k);for(let a=0;a<4;a++){g.save();g.rotate(a*TAU/4+.1);ink(g,arcPts(88,-1.25,-.3,2,4),16,{taper:1,c:INK});ink(g,arcPts(88,-1.25,-.3,2,4),10,{taper:1,c:CY});g.restore()}
 for(let a=0;a<4;a++){g.save();g.rotate(a*TAU/4);S(g,'M-28,-22 C-20,-54 -12,-82 4,-112 C18,-80 28,-50 26,-20 L0,4 Z',a%2?'#fff6dc':'#efe0bd','#b9a2b0',{lw:6,sh:[-13,-2]});line(g,'M2,-102 C2,-70 0,-40 -2,-8',3.2,{c:'#8f7f9c'});g.restore()}
 S(g,'M-20,-4 L0,-22 L20,2 L2,20 Z',CY,CYS,{lw:5,sh:[-4,-5]});g.restore()};
shot200('blade_star',270,270,[135,135],(g,i)=>fxRim(g,MAGIC,h=>paper(h,i)),{turns:false,spin:-9});
shot200('blade_star_ultra',450,450,[225,225],(g,i)=>fxRim(g,ULTRA,h=>paper(h,i,1.72)),{turns:false,spin:-9});
// star chunk, falls from the upper right
const rock=(g,i,k=1)=>{g.save();g.scale(k,k);const t=i/3;g.save();g.rotate(109*Math.PI/180);S(g,fxTongue(10,0,300,84,t),'#f2405a','#a5245c',{lw:6,sh:[-4,-18]});S(g,fxTongue(10,4,230,56,t+.35),'#ff9a5c',null,{lw:0});S(g,fxTongue(10,0,170,34,t+.7),CY,null,{lw:0});S(g,fxTongue(10,0,110,18,t+.2),CYL,null,{lw:0});g.restore();
 S(g,'M-74,-24 L-40,-34 L-22,-82 L18,-52 L66,-58 L58,-12 L92,24 L48,38 L34,82 L-8,62 L-54,74 L-52,32 L-90,10 Z','#8b7fd0','#463c86',{lw:8,sh:[-20,-18]});
 S(g,'M-20,-26 L16,-32 L32,-6 L20,24 L-10,28 L-30,4 Z',CY,CYS,{lw:5,sh:[-6,-8]});S(g,'M-6,-12 L10,-14 L16,2 L4,12 L-10,6 Z','#f4ffff',null,{lw:0});line(g,'M32,-6 L54,-12',4.4);line(g,'M20,24 L32,42',4.4);line(g,'M-30,4 L-54,8',4.4);line(g,'M-20,-26 L-28,-48',4.4);line(g,'M-46,-22 L-30,-26',5,{c:'#d5ccff'});g.restore()};
shot200('meteor',380,500,[150,380],(g,i)=>fxRim(g,MAGIC,h=>rock(h,i)),{turns:false});
shot200('doom_meteor',600,780,[235,580],(g,i)=>fxRim(g,ULTRA,h=>rock(h,i,1.55)),{turns:false});
}
