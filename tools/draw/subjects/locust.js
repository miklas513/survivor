// Sandschwirrer: wind-up toy with paper wings; the key on its back turns.
creature('locust',{w:560,h:500,foot:[255,450],upm:158,seed:831,lw:1.45,shadow:[.95,.45],draw:(g,i)=>{const t=i/8,a=t*TAU,up=Math.sin(a*2),y=-172+Math.cos(a)*7+up*5;
 const wing=(far)=>{g.save();g.translate(far?8:-8,-34);g.rotate((up*.62-.32)*(far?.85:1));g.scale(far?.9:1,(.62+.38*Math.abs(up)));const c=far?['#cdbfc0','#9588a6']:MD.cream;
  mdPiece(g,[[0,0,1],[-26,-52],[-86,-112],[-148,-124,1],[-136,-90],[-154,-66,1],[-122,-44],[-118,-18,1],[-66,-6]],c,{lw:5.5,sh:[-5,-14],in(h){for(const e of[[-140,-116],[-146,-66],[-112,-22]])line(h,`M0,0 L${e[0]},${e[1]}`,3,{c:'#8c7c9a'});if(!far){line(h,'M-60,-62 L-96,-82',5,{c:'#c96a58'});line(h,'M-70,-44 L-104,-56',5,{c:'#c96a58'});line(h,'M-60,-28 L-92,-34',5,{c:'#c96a58'})}}});
  if(!far){mdPiece(g,[[-100,-98,1],[-76,-108,1],[-68,-88,1],[-92,-78,1]],['#9fb4c9','#6d80a4'],{lw:3,sh:[-3,-3]})}g.restore()};
 g.save();g.translate(0,y);g.rotate(.1+up*.05);
 wing(true);
 // legs hang down, the big hind leg with a spring
 mdTube(g,[[18,16],[30,46],[20,66+up*4]],8,MD.dark,{ink:4.5});mdTube(g,[[40,10],[56,36],[46,56-up*4]],8,MD.dark,{ink:4.5});
 // tail of tin rings
 mdPiece(g,[[-20,-26],[-70,-24],[-122,-4],[-136,14,1],[-110,22],[-60,26],[-18,26]],MD.rust,{lw:6,sh:[-6,-14],in(h){for(const x of[-44,-68,-92,-114])line(h,`M${x+6},-40 Q${x-6},0 ${x+8},36`,4,{taper:0})}});
 // key
 g.save();g.translate(-46,-28);mdTube(g,[[0,0],[-6,-26]],9,MD.steel,{ink:4});g.translate(-8,-40);g.scale(.62+.38*Math.abs(Math.cos(a)),1);for(const s of[-1,1])S(g,mdOval(s*19,-4,18,15),MD.steel[0],MD.steel[1],{lw:5,sh:[-4,-4]});for(const s of[-1,1]){g.fillStyle=INK;g.beginPath();g.ellipse(s*20,-4,6,5,0,0,7);g.fill()}g.restore();
 // body
 mdPiece(g,[[-34,22],[-36,-22],[-6,-40],[36,-36],[54,-10],[44,22],[6,34]],MD.rust,{lw:6,sh:[-10,-14],in(h){line(h,'M-14,-44 Q-24,0 -8,40',4,{taper:0});line(h,'M-6,18 Q20,24 50,12',9,{c:'#e6c98e',taper:0})}});
 mdTube(g,[[-10,14],[-52,-18+up*3],[-84,40],[-66,66]],13,MD.dark,{ink:5,rings:9});mdPiece(g,[[-76,60],[-52,60],[-40,74,1],[-78,76,1]],MD.dark,{lw:4});
 // head with two big glass eyes
 g.save();g.translate(64,-14);g.rotate(up*.06);mdPiece(g,[[-20,22],[-26,-18],[0,-38],[32,-26],[46,4],[36,32],[8,38]],MD.brass,{lw:6,sh:[-9,-12]});
 mdLens(g,14,-10,17,MD.steel,{lid:1.25,lid2:.5,b:18,lw:7});line(g,'M16,22 L40,18',5,{taper:0});line(g,'M22,18 L22,26',3);line(g,'M31,16 L31,24',3);
 for(const s of[0,1])mdTube(g,[[-4+s*14,-34],[6+s*18,-62],[30+s*20,-74+up*5+s*6]],4.5,MD.dark,{ink:4});g.restore();
 wing(false);g.restore()}});
