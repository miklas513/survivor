// what the ice ship drives out of the ground
prop('ice_spike',{w:220,h:330,foot:[110,280],upm:170,variants:3,shadow:null,draw:(g,v)=>{const a=[0,.1,-.1][v];
 g.save();g.rotate(a);fhShard(g,[[-34,8],[-52,-80],[-58,-122],[-30,-70],[-14,4]],{c:'#a9d3ef',s:'#6f9fd6'});fhShard(g,[[12,6],[34,-90],[54,-150],[52,-60],[38,10]],{c:'#a9d3ef',s:'#6f9fd6'});
 fhShard(g,[[-30,10],[-30,-110],[-4,-238],[14,-170],[30,-60],[28,12]],{lw:6.5,c:'#dff4fc',s:'#7fb0e0',sh:[-16,-4]});line(g,'M-2,-210 C4,-130 2,-70 0,-10',4,{c:'#5b88c4'});g.restore();
 for(const[x,y,w]of[[-52,6,20],[-22,14,24],[16,15,24],[50,7,20]])S(g,`M${x-w},${y+4} L${x-w*.5},${y-22} L${x+w*.3},${y-14} L${x+w},${y+6} Z`,FH.snow,FH.snows,{lw:4.4,sh:[-5,-6]})}});
