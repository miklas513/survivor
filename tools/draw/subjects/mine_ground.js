// drilled rock with trodden ways, rails and dropped tools
seed=5151;tile('mine',1024,(g,n)=>{paintGround(g,n,'#b2a2c2',['#c0b2ce','#a392b5','#a998ba','#bbabc9']);pebbles(g,n,8,['#8f80a8','#9a8bb2'])});
seed=727;tile('mine_way',1024,(g,n)=>{paintGround(g,n,'#c8b8c6',['#d5c7d0','#b5a3b8','#cdbdc8'],{al:.3});pebbles(g,n,10,['#a392b0','#b0a0b8'])});
{const stone=(h,x,y,r,k)=>{h.save();h.translate(x,y);h.scale(r/50,r/50);S(h,ROCKS[k],'#9c8eb4','#73658f',{lw:0,sh:[-12,-16]});h.restore()};
cover('mine',{seed:1501,items:[
 {w:150,h:90,foot:[75,72],count:8,group:2,versions:3,draw:(g,v)=>{stone(g,-20,0,26,v);stone(g,18,6,17,(v+1)%3)}},
 {w:110,h:110,foot:[55,96],count:2,group:2,versions:2,draw:(g,v)=>{for(const[x,l,w,t]of v?[[-10,46,9,-.3],[10,34,8,.4]]:[[0,54,10,.1],[-16,30,7,-.6],[16,28,7,.7]]){shard(g,x,0,l,w,t,['#dc92c4','#9c5a9c'],.01)}}},
 {w:420,h:190,foot:[210,95],count:1,flat:true,versions:2,draw:(g,v)=>{for(let k=0;k<5;k++)S(g,`M${-164+k*76},-66 l34,${rr(-5,5)} l${rr(-4,4)},134 l-34,${rr(-4,4)} Z`,'#8f7888','#72607c',{lw:0});for(const y of[-40,34]){const e=v&&y<0?90:190;S(g,`M-190,${y-7} L${e},${y-9} L${e-4},${y+7} L-190,${y+8} Z`,'#8d90ac','#666a90',{lw:0,ang:0});line(g,`M-186,${y-4} L${e-6},${y-5}`,2.6,{c:'#c9cde0'})}}},
 {w:190,h:120,foot:[95,60],count:1,flat:true,versions:2,draw:(g,v)=>{g.rotate(v?-.4:.3);if(v){S(g,'M-70,-5 L60,-6 L60,6 L-70,7 Z','#98808a','#74607c',{lw:0});S(g,'M44,-44 C72,-20 72,22 46,44 C58,14 56,-14 44,-44 Z','#8d90ac','#666a90',{lw:0})}else{S(g,'M-70,-14 L70,-10 L62,12 L-64,16 Z','#98808a','#74607c',{lw:0,ang:0});g.fillStyle='#5f5580';for(const x of[-52,48]){g.beginPath();g.arc(x,1,3.4,0,7);g.fill()}}}}]})}
