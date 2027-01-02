// Glutrüde: heavy iron dog with a coal fire behind the ribs and a stove pipe as tail.
creature('hellhound',{w:600,h:400,foot:[285,345],upm:158,seed:941,lw:1.5,shadow:[1.6,.6],draw:(g,i)=>{const c=['#96504a','#5c2e49'],f=['#743d47','#45243f'],q=mdGallop(i,8,{step:96,lift:34,pitch:.11,hop:16}),paw=[[-14,2,1],[-15,-14],[4,-20],[26,-10],[30,3,1]];
 g.save();g.translate(0,q.bob);for(const k of[0,2])mdHoundLeg(g,q,k,{x:k?64:-62,y:-92,l:48,far:1,c:f,w:[17,13,11],paw});
 g.save();g.translate(0,-106);g.rotate(q.pitch);
 mdTube(g,[[-84,-10],[-114,-28],[-122,-58-q.s*6]],18,MD.steel,{ink:5.5,rings:13});mdPiece(g,[[-140,-62-q.s*6,1],[-106,-66-q.s*6,1],[-108,-50-q.s*6,1],[-136,-46-q.s*6,1]],MD.rust,{lw:4.6});for(const k of[0,1]){const u=(i/8+k*.5)%1;hoPuff(g,-128-u*36,-84-q.s*6-u*22,14,u)}
 // body like a stove
 mdPiece(g,[[-98,-4],[-92,-44],[-40,-56],[30,-60],[84,-50],[100,-10],[84,34],[10,44],[-66,38],[-94,24]],c,{lw:7,sh:[-12,-18],in(h){line(h,'M-90,-34 Q0,-54 90,-38',7,{c:'#cf8f78'})}});
 mdPiece(g,[[-58,-26,1],[38,-32,1],[44,20],[30,30],[-48,30],[-58,20]],[HO.hot,'#d98a2b'],{lw:5.5,in(h){for(const[x,y,r]of[[-42,20,15],[-16,24,17],[12,22,16],[34,20,14],[-28,6,11],[2,6,12]])S(h,mdOval(x,y,r,r*.8),'#3a3358','#272348',{lw:3});h.globalAlpha=.8;h.fillStyle=HO.white;h.beginPath();h.ellipse(-8,-12,30,8+(i%2)*3,0,0,7);h.fill();h.globalAlpha=1}});
 for(const x of[-36,-12,12])line(g,`M${x},-32 Q${x-8},0 ${x+2},32`,8,{taper:0});
 for(const[x,h]of[[-70,20],[-36,24],[0,26],[36,24]])mdPiece(g,[[x-11,-50,1],[x-4,-54-h,1],[x+13,-52,1]],MD.rust,{lw:4.6,sh:[-4,-3]});
 // neck and head
 mdTube(g,[[78,-28],[104,-52]],44,c,{ink:6.5,rings:12,rw:3.4,cap:'butt'});mdPiece(g,[[70,-62,1],[92,-74,1],[116,-26,1],[94,-12,1]],MD.brass,{lw:5});
 g.save();g.translate(116,-62);g.rotate(.06-q.pitch*.8);const jaw=.14+Math.abs(q.s)*.2;
 for(const[x,k]of[[10,f],[-16,c]])mdPiece(g,[[x-10,-24,1],[x-22,-64,1],[x+16,-34,1]],k,{lw:5});
 grp(g,0,14,0,0,jaw,()=>{hoMelt(g,[[8,2],[62,2],[56,18],[14,20]]);mdPiece(g,[[-10,10],[30,20],[76,12,1],[76,28],[30,42],[-4,34]],HO.iron,{lw:5.5});for(const x of[30,48,66])mdPiece(g,[[x-7,17,1],[x+7,16,1],[x+1,0,1]],MD.cream,{lw:3,sh:[0,0]})});
 mdPiece(g,[[-32,16],[-36,-20],[-8,-38],[28,-34],[56,-16],[86,-10,1],[90,10,1],[40,14],[6,22]],c,{lw:6.5,sh:[-8,-13]});for(const x of[42,60,78])mdPiece(g,[[x-7,10,1],[x+7,9,1],[x,26,1]],MD.cream,{lw:3,sh:[0,0]});
 mdEye(g,24,-15,10,'#ffb52e','#fff3c0');line(g,'M0,-30 L44,-14',8.5,{taper:0});mdBolt(g,-14,-2,6);line(g,'M70,-4 L78,-2',5,{taper:0});
 g.restore();g.restore();for(const k of[1,3])mdHoundLeg(g,q,k,{x:k>1?52:-76,y:-90,l:48,far:0,c,w:[20,15,13],paw,pc:MD.dark});g.restore()}});
