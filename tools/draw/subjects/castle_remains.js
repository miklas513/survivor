// small broken things with candles; nothing to bump into, so they have no ink
{const W=['#b3927f','#8a6c78'],lw=0,candle=(g,x,y,s)=>foAt(g,x,y,0,h=>{S(h,'M-9,2 L-8,-30 L9,-31 L10,2 Z','#f2e6cb','#c9b3b0',{lw:2.4});S(h,'M0,-34 C-10,-44 -4,-54 2,-64 C10,-54 12,-44 4,-34 Z','#ffd06a','#f0a24e',{lw:0});S(h,'M-18,0 L20,0 L14,8 L-14,8 Z','#a7afc4','#7d86a4',{lw:2.4})},s);
prop('castle_remains',{w:360,h:240,foot:[180,190],upm:140,variants:3,seed:2500,shadow:[1.7,.8],draw:(g,v)=>{
 if(v==0){ // broken deck chair
  S(g,'M-92,10 L-78,8 L-10,-84 L-24,-90 Z',...W,{lw:2.6});S(g,'M-16,-92 L74,6 L90,4 L0,-100 Z',...W,{lw:2.6});S(g,'M-26,-82 C-50,-40 -40,-20 -6,-24 C20,-26 36,-16 52,-8 L66,-20 C40,-40 10,-50 -6,-96 Z','#c98f9a','#8f6486',{lw:2.6,in(h){for(const x of[-34,-8,18,44])line(h,`M${x-10},-100 L${x+6},10`,7,{c:'#efe0cf',taper:0})}});candle(g,106,8,1)}
 if(v==1){ // split crate
  S(g,'M-84,8 L-80,-60 L4,-64 L10,6 Z',...W,{lw:2.6,sh:[-10,-8],in(h){for(const y of[-42,-20])line(h,`M-90,${y} L14,${y-2}`,3)}});S(g,'M-88,-56 L-44,-92 L50,-84 L8,-60 Z','#d2b594','#a98c8a',{lw:2.6});S(g,'M22,10 L96,-14 L100,-2 L30,20 Z',...W,{lw:2.6});candle(g,-26,-74,.9);candle(g,62,22,1.05)}
 if(v==2){ // small keg on its side, candles
  S(g,'M-78,6 C-90,-24 -84,-54 -66,-66 L24,-68 C44,-50 46,-16 30,8 Z',...W,{lw:2.6,sh:[-10,-14]});S(g,'M-52,8 C-62,-20 -58,-50 -44,-68 L-30,-68 C-44,-48 -46,-18 -38,8 Z','#a7afc4','#7d86a4',{lw:2.4});S(g,'M10,-66 C36,-56 42,-10 18,8 C-4,-2 -8,-56 10,-66 Z','#d2b594','#a98c8a',{lw:2.6});candle(g,72,10,1.1);candle(g,100,20,.8);candle(g,-100,16,.85)}
}});}
