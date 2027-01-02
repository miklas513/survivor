// Ember factory: iron tones, molten metal and smoke. Names start with "ho".
const HO={iron:['#5d638c','#363a66'],pale:['#b6bccd','#71789a'],plum:['#7b5a80','#483763'],gas:['#5f9c86','#37627a'],hot:'#f5bd35',white:'#fff1b0',soot:['#3d3f68','#272a50']};
// molten metal: yellow with a pale core and a dark rim
function hoMelt(g,p,o={}){S(g,typeof p==='string'?p:mdPath(p),HO.hot,'#d98a2b',{lw:o.lw??5,sh:o.sh||[-5,-6],wob:1,in:o.in})}
function hoDrop(g,x,y,r){hoMelt(g,[[x,y-r*1.9,1],[x+r*.9,y],[x,y+r],[x-r*.9,y]],{lw:3.6,sh:[-2,-2]})}
// smoke ball of a few lumps; k = age 0..1
function hoPuff(g,x,y,r,k=0,c=['#a899b0','#7d6c93']){const q=r*(.6+k*.7);S(g,mdPath([[x-q,y+q*.2],[x-q*.8,y-q*.6],[x-q*.1,y-q],[x+q*.75,y-q*.65],[x+q,y+q*.15],[x+q*.5,y+q*.75],[x-q*.5,y+q*.7]]),c[0],c[1],{lw:3.6,sh:[-r*.25,-r*.25]});line(g,`M${x-q*.4},${y-q*.1} q${q*.3},${-q*.5} ${q*.7},${-q*.1}`,2.4)}
