// Sandschakal: thin dog with radar dishes instead of ears.
creature('jackal',{w:560,h:400,foot:[270,345],upm:165,seed:841,lw:1.45,shadow:[1.4,.5],draw:(g,i)=>{const c=['#5f5b93','#3a3568'],f=['#4a4779','#302c5a'],q=mdGallop(i,8,{step:104,lift:40});
 g.save();g.translate(0,q.bob);
 for(const[k,far]of[[0,1],[2,1]])mdHoundLeg(g,q,k,{x:k?66:-68,y:-112,l:58,far,c:f,w:[13,8,6]});
 g.save();g.translate(0,-118);g.rotate(q.pitch);
 // tail: aerial with a ball
 mdTube(g,[[-76,-8],[-116,-30-q.s*8],[-146,-62-q.s*16]],8,MD.steel,{ink:4.5,rings:10});mdBolt(g,-149,-66-q.s*16,7,'#e0785a');
 // body: ribs and a thin waist
 mdPiece(g,[[-92,-6],[-78,-34],[-30,-28],[30,-40],[78,-38],[92,-4],[70,30],[24,24],[-24,4],[-58,22],[-86,18]],c,{lw:6,sh:[-10,-16],in(h){for(const x of[18,36,54])line(h,`M${x},-30 Q${x-12},0 ${x+2},24`,3.6,{c:INK});line(h,'M-90,-14 Q-20,-20 90,-26',6,{c:'#8f89c2'})}});
 mdPiece(g,[[-58,-26,1],[-30,-24,1],[-32,0,1],[-60,-4,1]],MD.brass,{lw:3.4,sh:[-4,-4]});mdBolt(g,-50,-18,2.2,INK);mdBolt(g,-39,-10,2.2,INK);
 // neck of rings
 mdTube(g,[[72,-22],[98,-54],[106,-86]],24,c,{rings:9,ink:6,cap:'butt'});
 g.save();g.translate(106,-98);g.rotate(.12-q.pitch*.8);
 const dish=(x,y,a,k,s)=>{g.save();g.translate(x,y);g.rotate(a);g.scale(s,s);mdTube(g,[[0,10],[0,-10]],8,MD.steel,{ink:4});S(g,'M-34,-44 C-30,-4 24,2 34,-32 C14,-50 -12,-56 -34,-44 Z',k[0],k[1],{lw:5,sh:[-5,-7]});S(g,'M-34,-44 C-20,-28 14,-20 34,-32 C18,-52 -14,-60 -34,-44 Z','#e8dcc4','#a99aae',{lw:4});line(g,'M0,-38 L6,-66',4,{taper:0});mdBolt(g,7,-68,4,'#e0785a');g.restore()};
 dish(14,-24,1.02,f,1.1);
 // head: long snout
 mdPiece(g,[[-26,10],[-28,-22],[0,-36],[30,-24],[74,-6],[92,4,1],[88,18],[40,26],[4,28]],c,{lw:6,sh:[-7,-12]});
 grp(g,20,18,0,0,.12+Math.abs(q.s)*.16,()=>mdPiece(g,[[16,16],[44,20],[82,18,1],[70,32],[28,36]],MD.steel,{lw:4.6,sh:[-3,-6]}));
 for(const x of[44,58,72])mdPiece(g,[[x-5,18,1],[x+5,17,1],[x,29,1]],MD.cream,{lw:2.6,sh:[0,0]});
 mdBolt(g,90,6,5.5,'#2b2350');mdEye(g,20,-8,9.5);line(g,'M-2,-20 L38,-8',6.5,{taper:0});
 dish(-16,-20,.5,MD.brass,1.38);
 g.restore();g.restore();
 for(const k of[1,3])mdHoundLeg(g,q,k,{x:k>1?56:-76,y:-108,l:58,far:0,c,w:[16,9,7]});
 g.restore()}});
