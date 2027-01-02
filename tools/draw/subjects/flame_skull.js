// Flammenhaube: a welding mask that flies, fire where the head was.
creature('flame_skull',{w:520,h:440,foot:[290,400],upm:150,seed:921,lw:1.45,shadow:[.95,.45],draw:(g,i)=>{const t=i/8,a=t*TAU,y=-172+Math.sin(a)*12,s=Math.cos(a);
 g.save();g.translate(0,y);g.rotate(.06+s*.05);
 // fire streams backwards
 g.save();g.translate(-26,0);g.rotate(-1.18+s*.06);mdFlame(g,0,24,128,178+(i%2)*14,i,{lw:5.5});g.restore();
 mdTube(g,[[-20,50],[-44,78+s*8],[-36,104+s*12]],7,MD.dark,{ink:4.5,rings:8});
 // mask, turned to the right
 mdPiece(g,[[-60,-56],[-44,-92],[4,-106],[52,-92],[72,-54],[74,-6],[62,46],[34,84,1],[2,88,1],[-34,62],[-58,14]],['#5e5f8f','#353763'],{lw:7,sh:[-18,-16],in(h){line(h,'M-44,-70 Q0,-96 60,-72',6,{c:'#9698c4'});line(h,'M-52,16 Q8,34 72,12',4.5,{taper:0});for(const x of[-10,8,26,44])line(h,`M${x},50 L${x-2},76`,5.5,{taper:0})}});
 // dark glass with two eyes behind it
 mdPiece(g,[[-34,-48,1],[64,-54,1],[66,-4,1],[-30,4,1]],MD.brass,{lw:5.5,sh:[-5,-6]});mdPiece(g,[[-22,-38,1],[54,-43,1],[55,-13,1],[-19,-6,1]],['#291e48','#291e48'],{lw:4});
 mdEye(g,0,-22,9,'#ffb52e','#fff3c0');mdEye(g,36,-26,9,'#ffb52e','#fff3c0');line(g,'M-16,-36 L12,-28',6,{taper:0});line(g,'M26,-32 L52,-41',6,{taper:0});line(g,'M44,-14 L54,-34',2.6,{c:'#c9c3e6'});
 mdBolt(g,-44,-22,7);line(g,'M-52,-74 L-38,-58 L-44,-46',4);
 // painted teeth, somebody's joke
 for(const x of[-14,4,22,40])mdPiece(g,[[x-8,24,1],[x+8,23,1],[x+1,40,1]],MD.cream,{lw:2.8,sh:[0,0]});
 g.restore();for(const[k,x]of[[0,-104],[1,-150]]){const q=(t*2+k*.5)%1;g.globalAlpha=1;hoDrop(g,x-q*40,y+30-q*60+k*30,6*(1-q)+2)}}});
