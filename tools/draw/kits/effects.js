// Effects kit: brush strokes, flames, splashes, coloured rims for magic, and colour-key drawings that the shaders tint.
const CY='#35e0ff',CYS='#1793c8',CYL='#d8fbff',GOLD='#ffc93c',GOLDS='#c47f35',VIO='#9a5cf0',VIOS='#5a2f9e';
// draws f on its own sheet and puts coloured copies behind it: [[colour, width in units], ...] from inside to outside
function fxRim(g,rims,f){const W=g.canvas.width,H=g.canvas.height,c=cv(W,H),h=c.getContext('2d'),T=g.getTransform(),s=Math.hypot(T.a,T.b);h.setTransform(T);f(h);
 g.save();g.setTransform(1,0,0,1,0,0);let w=0;const all=rims.map(([col,add])=>{w+=add;return[col,w]}).reverse();
 for(const[col,r]of all){const q=cv(W,H),k=q.getContext('2d');k.drawImage(c,0,0);k.drawImage(c,0,0);k.globalCompositeOperation='source-in';k.fillStyle=col;k.fillRect(0,0,W,H);for(let i=0;i<18;i++){const a=i/18*TAU;g.drawImage(q,Math.cos(a)*r*s,Math.sin(a)*r*s)}}
 g.drawImage(c,0,0);g.restore()}
// dry brush stroke along a path: full at the start, torn into bristles at the end
function fxStroke(g,d,w,cols,o={}){const p=sample(d,3),N=p.length,n=Math.max(4,Math.round(w/3)),tail=o.tail??.45;g.save();g.lineCap='round';g.lineJoin='round';
 const nor=p.map((q,i)=>{const a=p[Math.max(0,i-1)],b=p[Math.min(N-1,i+1)],l=Math.hypot(b[0]-a[0],b[1]-a[1])||1;return[-(b[1]-a[1])/l,(b[0]-a[0])/l]});
 const prof=o.prof||(t=>Math.min(1,.25+t*6)*(1-.55*t*t));
 for(let i=0;i<n;i++){const u=(i/(n-1)-.5),from=Math.floor(N*(Math.abs(u)*.1+rr(0,.03))),to=Math.floor(N*(1-tail*rr(0,1)*(.35+Math.abs(u)*1.3)))-1;if(to-from<3)continue;
  g.strokeStyle=cols[R()<(o.mix??.35)?1:0];g.lineWidth=w/n*rr(1.15,1.9);g.beginPath();for(let k=from;k<=to;k++){const t=k/(N-1),z=u*w*prof(t);const x=p[k][0]+nor[k][0]*z,y=p[k][1]+nor[k][1]*z;k===from?g.moveTo(x,y):g.lineTo(x,y)}g.stroke()}
 g.restore()}
// tongue of fire or magic: closed wavy shape pointing to the left, length l, thickness h
function fxTongue(x,y,l,h,t){const a=Math.sin(t*TAU)*h*.28,b=Math.cos(t*TAU)*h*.22;return`M${x},${y-h} C${x-l*.25},${y-h*1.15+b} ${x-l*.45},${y-h*.35+a} ${x-l*.7},${y-h*.75+a} C${x-l*.6},${y-h*.3+a} ${x-l*.75},${y-h*.1+b} ${x-l},${y-h*.05+a*1.6} C${x-l*.75},${y+h*.25-b} ${x-l*.7},${y+h*.3+a} ${x-l*.82},${y+h*.7-b} C${x-l*.5},${y+h*.5} ${x-l*.35},${y+h*1.05+b} ${x},${y+h} Z`}
// colour keys: red = colour, black = its shade, green = second colour, blue = ink
const KL='#ff0000',KS='#000000',KA='#00ff00',KI='#0000ff';
function kFill(g,d,f,o={}){const p=wob(typeof d==='string'?sample(d):d,o.wob??1.5);trace(g,p);g.fillStyle=f;g.fill();if(o.lw)ink(g,p,o.lw,{c:o.c||KI,cw:o.cw});return p}
function kLine(g,d,w,c=KI,o={}){ink(g,wob(typeof d==='string'?sample(d,1.5):d,o.a??1.2),w,{taper:1,c,...o})}
const arcPts=(r,a0,a1,wave=0,k=5)=>{const n=Math.max(8,Math.ceil(Math.abs(a1-a0)*r/3)),o=[];for(let i=0;i<=n;i++){const a=a0+(a1-a0)*i/n,q=r+Math.sin(a*k)*wave;o.push([Math.cos(a)*q,Math.sin(a)*q])}return o};
// brushed circle line made of bristles, ends overlap like a real brush circle
function kBrushRing(g,r,w,c,o={}){const a0=o.from??-2,turn=o.turn??TAU*1.02,n=Math.round(w/1.9);g.save();g.lineCap='round';g.strokeStyle=c;for(let i=0;i<n;i++){const u=i/(n-1||1)-.5,s=a0+rr(0,.06)+Math.abs(u)*.05,e=a0+turn*(1-rr(0,o.tail??.22)*(.3+Math.abs(u)*1.4));g.lineWidth=rr(1.6,3.2);const p=arcPts(r+u*w,s,e,o.wave??1,3);g.beginPath();p.forEach(([x,y],k)=>k?g.lineTo(x,y):g.moveTo(x,y));g.stroke()}g.restore()}
function wob2(r,t){const p=arcPts(r,0,TAU,r*.045,5);return'M'+p.map(([x,y])=>{const q=rot(x,y,t);return q[0].toFixed(1)+','+q[1].toFixed(1)}).join(' L')+'Z'}
function burst(x,y,r,q,n,t){let d='';for(let i=0;i<n*2;i++){const a=i*Math.PI/n+t,k=i%2?q:r*(i%4?.8:1);d+=(i?'L':'M')+(x+Math.sin(a)*k).toFixed(1)+','+(y-Math.cos(a)*k).toFixed(1)}return d+'Z'}
