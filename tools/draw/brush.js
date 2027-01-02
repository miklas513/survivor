// Brush engine: uneven ink, colour slightly off the line, shadow, dry brush marks.
let GB=1,seed=7,DEF=null,part=0,s2=1;const Q=()=>{s2=(s2*16807)%2147483647;return (s2-1)/2147483646};const qq=(a,b)=>a+(b-a)*Q();const R=()=>{seed=(seed*16807)%2147483647;return (seed-1)/2147483646};const rr=(a,b)=>a+(b-a)*R();
const INK='#1b2140';let LW=1;
const svg=document.createElementNS('http://www.w3.org/2000/svg','path');
function sample(d,step=2){svg.setAttribute('d',d);const L=svg.getTotalLength(),n=Math.max(4,Math.ceil(L/step)),o=[];for(let i=0;i<=n;i++){const p=svg.getPointAtLength(L*i/n);o.push(DEF?DEF(p.x,p.y):[p.x,p.y])}return o}
function noise(){const a=Array.from({length:256},()=>R()*2-1);return x=>{const i=Math.floor(x),f=x-i,s=f*f*(3-2*f);return a[i&255]*(1-s)+a[(i+1)&255]*s}}
function wob(p,a=1.6){const n1=noise(),n2=noise();return p.map(([x,y],i)=>[x+n1(i*.045)*a,y+n2(i*.045)*a])}
function trace(g,p){g.beginPath();p.forEach(([x,y],i)=>i?g.lineTo(x,y):g.moveTo(x,y));g.closePath()}
function ink(g,p,w=4,o={}){const n=noise(),N=p.length;g.strokeStyle=o.c||INK;g.lineCap="round";for(let i=0;i<N;i++){const t=i/(N-1);let r=w*LW*(.62+.38*n(i*.03));
 if(o.taper)r*=Math.pow(Math.sin(Math.PI*Math.min(1,Math.max(0,t*.92+.04))),.6);
 if(o.heavy!==0&&!o.taper){const a=p[Math.max(0,i-2)],b=p[Math.min(N-1,i+2)];const dx=b[0]-a[0],dy=b[1]-a[1],l=Math.hypot(dx,dy)||1;r*=1+.38*((o.cw?-1:1)*(-dy*.5+dx*.8)/l)*-1}
 r=Math.max(1,r);const q=p[Math.min(N-1,i+1)];g.lineWidth=r;g.beginPath();g.moveTo(p[i][0],p[i][1]);g.lineTo(q[0]+.01,q[1]);g.stroke()}}
function line(g,d,w=3,o={}){ink(g,wob(sample(d,1.5),o.a??1.2),w,{taper:1,...o})}
function dry(g,x,y,len,ang,w,c,al=.35){g.save();g.translate(x,y);g.rotate(ang);g.strokeStyle=c;g.lineCap='round';const k=Math.max(4,w/2.2|0);for(let i=0;i<k;i++){const o=(i/(k-1)-.5)*w;g.globalAlpha=al*qq(.25,1);g.lineWidth=qq(.8,3.2);const s=qq(-.5,-.38)*len,e=qq(.28,.5)*len;g.beginPath();g.moveTo(s,o+qq(-1,1));g.quadraticCurveTo(0,o+qq(-4,4)-w*.12,e,o+qq(-2,2));g.stroke()}g.restore()}
function box(p){let a=1e9,b=1e9,c=-1e9,d=-1e9;for(const[x,y]of p){a=Math.min(a,x);b=Math.min(b,y);c=Math.max(c,x);d=Math.max(d,y)}return[a,b,c,d]}
// one painted piece: colour, shadow on the lower right, brush marks, ink line
function S(g,d,f,s,o={}){const p=wob(sample(d),o.wob??1.8),sh=o.sh||[-9,-10],b=box(p);g.save();g.translate(o.mis?.[0]??1.4,o.mis?.[1]??1.2);trace(g,p);g.fillStyle=f;g.fill();g.restore();
 g.save();trace(g,p);g.clip();
 if(s){const q=wob(p,5);g.beginPath();g.rect(b[0]-60,b[1]-60,b[2]-b[0]+120,b[3]-b[1]+120);q.forEach(([x,y],i)=>i?g.lineTo(x+sh[0],y+sh[1]):g.moveTo(x+sh[0],y+sh[1]));g.closePath();g.fillStyle=s;g.fill('evenodd')}
 s2=1000+(++part)*7919;const area=(b[2]-b[0])*(b[3]-b[1]),n=Math.min(26,2+area/1800);for(let i=0;i<n;i++)dry(g,qq(b[0],b[2]),qq(b[1],b[3]),qq(25,70),o.ang??qq(-1.9,-1.2),qq(8,20),Q()<.5?'#ffffff':s||INK,Q()<.5?.13:.28);
 if(o.in)o.in(g);g.restore();if(o.lw!==0)ink(g,p,o.lw||5,{cw:o.cw})}
function star4(x,y,r,t=0){let d='';for(let i=0;i<8;i++){const a=i*Math.PI/4+t,q=i%2?r*.36:r*(i%4?.8:1);d+=(i?'L':'M')+(x+Math.sin(a)*q).toFixed(1)+','+(y-Math.cos(a)*q).toFixed(1)}return d+'Z'}
function glow(g,c,b,f){g.save();g.shadowColor=c;g.shadowBlur=b*GB;f();g.restore()}

function at(g,x,y,s,f,flip=1){g.save();g.translate(x,y);g.scale(s*flip,s);f(g);g.restore()}
function grp(g,px,py,dx,dy,a,f){g.save();g.translate(px+dx,py+dy);g.rotate(a);g.translate(-px,-py);f();g.restore()}
function grain(g,x,y,w,h){const n=document.createElement('canvas');n.width=w/2;n.height=h/2;const k=n.getContext('2d'),d=k.createImageData(n.width,n.height);for(let i=0;i<d.data.length;i+=4){const v=R()*255;d.data[i]=d.data[i+1]=d.data[i+2]=v;d.data[i+3]=20}k.putImageData(d,0,0);g.save();g.globalCompositeOperation='overlay';g.drawImage(n,x,y,w,h);g.restore()}
