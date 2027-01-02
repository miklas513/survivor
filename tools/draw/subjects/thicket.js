// hedge of a few thick ship's ropes with thorns, can be broken
{const side=(g,w,h,v)=>{let d=`M6,0 L8,${-h*.82}`;const n=Math.max(2,Math.round(w/150));for(let i=0;i<n;i++){const a=8+(w-16)*i/n,b=8+(w-16)*(i+1)/n;d+=` Q${(a+b)/2},${-h-rr(20,52)} ${b},${-h*.84}`}S(g,d+` L${w-6},0 Z`,'#6fa58f','#3f6f78',{lw:6.5,sh:[-16,-26]});
 const W=(a,b,k)=>x=>-h*a+Math.sin(x/w*Math.max(2.2,w/150)+b)*h*k;
 for(const[x,a]of[[.1,-.3],[.34,.15],[.6,-.1],[.86,.3]])foThorn(g,w*x,-h*.92,a,1.05);
 foRope(g,-6,w+6,W(.28,v*2+1,.13),25);foRope(g,-6,w+6,W(.7,v*2+4,.14),25,'#bfa27f','#84697a');
 if(w>300){for(const x of[.2,.72])foRope(g,w*x-20,w*x+150,y=>-h*.06-(y-w*x+20)*1.02,21,'#d8c8a4','#9a8584')}
 for(const[x,y,a]of w>300?[[.13,.3,-.5],[.47,.62,.4],[.56,.22,-.2],[.9,.5,.5]]:[[.3,.3,-.4],[.72,.6,.4]])foThorn(g,w*x,-h*y,a,.85)};
block('thicket',{size:[5.0,1.4,1.1],over:.3,side,end:side,top:(g,w,d)=>{S(g,`M2,2 L${w-2},2 L${w-2},${d-2} L2,${d-2} Z`,'#7fb59b','#56897f',{lw:0});foRope(g,-6,w+6,x=>d*.36+Math.sin(x/110)*d*.14,24);foRope(g,-6,w+6,x=>d*.74+Math.sin(x/130+2)*d*.1,22,'#bfa27f','#84697a');for(const[x,y,a]of[[.16,.6,-.3],[.42,.4,.4],[.66,.7,-.2],[.88,.45,.3]])foThorn(g,w*x,d*y,a,.85)}});}
