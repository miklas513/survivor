// Kristallbagger: little digger on stumpy track feet, crystals burst out of its back
creature('crystal_golem',{w:700,h:560,foot:[300,495],upm:158,frames:8,seed:531,shadow:[2,.95],draw:(g,i)=>{const P=botWalk(i,8,{k:.7}),t=turn(i),a=Math.sin(t),c=Math.cos(t);
 const track=(x,l)=>grp(g,x,-60,l[0]*1.6,l[1],l[2]*.5,()=>{S(g,`M${x-15},-110 L${x+15},-110 L${x+14},-40 L${x-14},-40 Z`,...MINE.steel,{lw:5,sh:[-6,-4]});S(g,`M${x-52},-28 C${x-54},-56 ${x-34},-60 ${x},-60 C${x+40},-60 ${x+58},-54 ${x+56},-26 C${x+56},4 ${x+38},8 ${x},8 C${x-38},8 ${x-52},2 ${x-52},-28 Z`,'#6c6890','#433e68',{lw:5.5,sh:[-8,-8]});for(let k=0;k<7;k++){const q=x-46+k*16;line(g,`M${q},-60 l0,10`,3.4);line(g,`M${q},8 l0,-10`,3.4)}for(const q of[-28,2,32])S(g,`M${x+q-12},-26 a12,12 0 1,1 24,1 a12,12 0 1,1 -24,-1 Z`,...MINE.brass,{lw:3.4,sh:[-4,-4]})});
 track(-56,P.l1);track(54,P.l2);
 g.save();g.translate(P.bx,P.by);g.translate(0,-110);g.rotate(P.rot*.7);g.translate(0,110);
 // small pincer
 pipe(g,`M-76,-196 Q-136,-200 -142,-150`,17,...MINE.steel);grp(g,-142,-146,0,0,a*.25,()=>{S(g,'M-160,-150 C-176,-130 -174,-106 -156,-92 C-154,-110 -148,-118 -140,-124 C-134,-116 -128,-108 -126,-92 C-108,-108 -110,-136 -126,-152 Z',...MINE.rust,{lw:5,sh:[-6,-7]})});
 shard(g,-64,-246,120,24,-.72);shard(g,-20,-262,150,28,-.24);shard(g,-92,-206,74,17,-1.1);shard(g,26,-262,92,20,.2);
 S(g,'M-92,-264 C-60,-276 50,-280 84,-266 C96,-220 96,-160 82,-112 C40,-98 -50,-98 -88,-110 C-102,-160 -104,-214 -92,-264 Z',...MINE.sea,{lw:7,sh:[-24,-14],in(h){S(h,'M-110,-138 L110,-142 L110,-90 L-110,-88 Z','#4c4a78','#302c58',{lw:4,sh:[-6,-6]});for(let k=-6;k<7;k++)S(h,`M${k*26-10},-138 l12,0 l-14,40 l-12,0 Z`,'#e0b25e',null,{lw:0});line(h,'M-60,-262 C-66,-220 -64,-180 -58,-144',3);for(const[x,y,l]of[[-84,-196,30],[62,-250,20],[72,-176,26]])line(h,`M${x},${y} l2,${l}`,8,{c:'#b56c52'})}});
 // cracks with crystal light
 line(g,'M-90,-226 L-70,-210 L-78,-192 L-58,-180',6,{c:'#a4479f'});line(g,'M-90,-226 L-70,-210 L-78,-192 L-58,-180',3,{c:'#ffb3df'});
 // cabin window with eyes behind bars
 S(g,'M-44,-246 C-10,-254 40,-254 64,-248 L70,-178 C40,-168 -10,-168 -42,-174 Z',MINE.dark,null,{lw:5.5});
 glow(g,'#ff5a2e',18,()=>{for(const q of['M-24,-216 L8,-206 L4,-192 C-10,-188 -22,-196 -24,-216 Z','M54,-220 L24,-206 L28,-192 C42,-188 52,-198 54,-220 Z']){trace(g,wob(sample(q),.8));g.fillStyle='#ff5a2e';g.fill();g.fill()}});g.fillStyle='#ffe2b0';for(const x of[-10,34]){g.beginPath();g.arc(x,-202,3.6,0,7);g.fill()}
 line(g,'M-46,-212 C0,-218 40,-218 70,-212',0.1,{c:'#0000'});line(g,'M14,-252 L16,-172',6,{taper:0});
 pipe(g,'M-30,-268 L-32,-296',17,...MINE.steel,{cap:'butt'});S(g,'M-48,-292 L-14,-296 L-16,-308 L-46,-304 Z',...MINE.rust,{lw:4});
 rivets(g,[[-78,-252],[74,-256],[-84,-152],[80,-156]],3.2);
 // the digger arm
 g.translate(78,-226);g.rotate(c*.07);g.translate(-78,226);
 pipe(g,'M78,-222 L168,-330',30,...MINE.sea);pipe(g,'M104,-238 L172,-300',8,...MINE.steel);
 g.translate(170,-330);g.rotate(a*.12);g.translate(-170,330);pipe(g,'M170,-330 L232,-206',23,...MINE.sea);
 S(g,'M190,-214 C214,-232 262,-226 276,-196 C286,-160 262,-124 222,-118 L214,-134 L202,-118 L196,-136 L182,-124 L182,-144 L166,-138 C172,-160 180,-190 190,-214 Z',...MINE.rust,{lw:6.5,sh:[-16,-12],in(h){line(h,'M206,-206 C240,-204 256,-180 244,-146',3.4);line(h,'M214,-216 C238,-216 256,-206 264,-190',5,{c:'#e6a987'})}});
 for(const[x,y]of[[78,-224],[170,-330],[226,-212]])S(g,`M${x-16},${y} a16,16 0 1,1 32,2 a16,16 0 1,1 -32,-2 Z`,...MINE.steel,{lw:4.6,sh:[-5,-5]});
 g.restore()}});
