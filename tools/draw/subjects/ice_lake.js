// clear ice, 10.4 m across; the edge lies at 5 m. Fish are drawn apart and swim in the shader
{const N=768,s=N/(10.4*163),c=cv(N,N),g=c.getContext('2d');seed=3131;LW=1.4;GB=s;g.scale(s,s);g.translate(5.2*163,5.2*163);
const ring=(r,salt,j)=>{const p=[];for(let i=0;i<26;i++){const t=i/26*TAU,q=r*163*(1+j*(fhH(i,salt)-.5));p.push([Math.cos(t)*q,Math.sin(t)*q])}return p};
S(g,fhBlob(ring(5.04,3,.045)),'#fbfdff','#b9cfe8',{lw:0,sh:[-12,-16]});ink(g,wob(sample(fhBlob(ring(5.04,3,.045)),4),1),4,{c:'#a9c1df',heavy:0});
const edge=fhBlob(ring(4.76,5,.05));g.save();trace(g,wob(sample(edge,4),2));g.clip();g.fillStyle='#a5d3e6';g.fillRect(-900,-900,1800,1800);
g.fillStyle='#8dc1db';trace(g,wob(sample(fhBlob(ring(3.9,8,.3)),4),8));g.fill();g.fillStyle='#79aecf';trace(g,wob(sample(fhBlob(ring(2.5,9,.5).map(([x,y])=>[x+70,y+40])),4),8));g.fill();
for(let i=0;i<70;i++)dry(g,rr(-760,760),rr(-760,760),rr(120,300),-.5+rr(-.12,.12),rr(14,40),R()<.6?'#d8f0f8':'#6ba1c8',.26);
// long white reflections, cracks, skate marks
for(const[x,y,l,w]of[[-420,-300,300,26],[-360,-240,190,14],[180,220,340,28],[260,290,200,14],[240,-420,220,20]]){g.save();g.translate(x,y);g.rotate(-.5);g.globalAlpha=.75;S(g,`M${-l/2},0 L${l/2},${-w} L${l/2-20},${w*.2} L${-l/2+10},${w} Z`,'#eefaff',null,{lw:0});g.restore()}
for(const d of['M-120,-60 L-40,-20 L30,-70 L120,-40 L230,-110','M-40,-20 L-70,70 L-30,160','M30,-70 L10,-170 L60,-240','M120,-40 L170,40 L150,120','M-70,70 L-180,110 L-250,80'])line(g,d,7,{c:'#effaff',a:3});
for(const d of['M-560,60 C-400,120 -300,220 -260,400','M-540,90 C-390,150 -290,240 -236,400','M520,-120 C420,-80 360,20 380,160'])line(g,d,4,{c:'#d3edf6'});
g.restore();ink(g,wob(sample(edge,4),2),7,{c:'#5f8fbf',heavy:0});put('pools/ice_lake',c);}
// fish shadow, four pictures of a tail beat, swims to the right
{const c=cv(512,64),g=c.getContext('2d');for(let i=0;i<4;i++){g.save();g.translate(i*128+68,32);const a=Math.sin(i/4*TAU);g.fillStyle='#2f5f8f';trace(g,sample(fhBlob([[50,0],[30,-15],[0,-19],[-26,-8-a*3],[-38,-2-a*9],[-38,4-a*9],[-26,9-a*3],[0,17],[30,14]])));g.fill();trace(g,sample(`M-34,${-a*8} L-60,${-15-a*15} L-54,${1-a*12} L-60,${16-a*15} Z`));g.fill();g.restore()}put('pools/fish',c)}
