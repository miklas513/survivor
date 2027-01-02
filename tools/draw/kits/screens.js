// Shared parts of menus, rooms and town.
const SC={plank:['#6b4f5c','#4b3850'],beam:['#a87f5e','#69495a'],sail:['#293059','#1f2447'],brass:['#f0b64a','#a8623a'],iron:['#a9b1c9','#666e94'],red:['#b8475a','#782f50'],teal:['#3f8f96','#27597a'],paper:['#f0e3c2','#cbb39c']};
// a rectangle with slightly crooked sides
function scRect(x,y,w,h,k=2){const r=()=>rr(-k,k);return`M${x+r()},${y+r()} L${x+w*.5},${y+r()} L${x+w+r()},${y+r()} L${x+w+r()},${y+h*.5} L${x+w+r()},${y+h+r()} L${x+w*.5},${y+h+r()} L${x+r()},${y+h+r()} L${x+r()},${y+h*.5} Z`}
function scFill(g,d,c,al=1){g.save();g.globalAlpha=al;trace(g,wob(sample(d),1.2));g.fillStyle=c;g.fill();g.restore()}
function scPath(d,a=1){return wob(sample(d),a)}
// rows of planks inside an area, flat and calm, with joints and nails
function scPlanks(g,x,y,w,h,rows,c,o={}){const t=h/rows;g.save();g.beginPath();g.rect(x,y,w,h);g.clip();for(let i=0;i<rows;i++){const yy=y+i*t;g.fillStyle=c[i%c.length];g.fillRect(x,yy-1,w,t+2);s2=77+i*131+(part++)*17;for(let k=0;k<w*t/(o.brush||5200)+1;k++)dry(g,qq(x,x+w),yy+qq(t*.2,t*.8),qq(60,170),qq(-.02,.02),qq(6,t*.5),k%2?'#ffffff':INK,k%2?.05:.12)}
 for(let i=0;i<rows;i++){const yy=y+i*t;if(i)line(g,`M${x-6},${yy+rr(-1,1)} C${x+w*.3},${yy+rr(-2,2)} ${x+w*.7},${yy+rr(-2,2)} ${x+w+6},${yy+rr(-1,1)}`,o.lw||3,{taper:0,heavy:0});const n=o.joints??1;for(let k=0;k<n;k++){const xx=x+w*((i*.37+k/n+.21)%1);line(g,`M${xx},${yy} L${xx+1},${yy+t}`,(o.lw||3)*.8,{taper:0,heavy:0});for(const s of[-1,1])icDot(g,xx+s*9,yy+t*.5,o.nail||2.4)}if(R()<.7){const gx=x+rr(.1,.8)*w;line(g,`M${gx},${yy+t*.5} q${t*.8},${-t*.14} ${t*1.7},0`,2)}}g.restore()}
// a length of rope
function scRope(g,d,w=9,c='#d9bf94'){const p=scPath(d,.8);ink(g,p,w+6,{heavy:0});ink(g,p,w,{c,heavy:0});for(let i=4;i<p.length-4;i+=Math.max(4,w*.62|0)){const a=p[i],b=p[i+1]||a,l=Math.hypot(b[0]-a[0],b[1]-a[1])||1,nx=-(b[1]-a[1])/l,ny=(b[0]-a[0])/l,tx=(b[0]-a[0])/l,ty=(b[1]-a[1])/l;g.strokeStyle='#7a5a58';g.lineWidth=1.6*LW;g.beginPath();g.moveTo(a[0]+nx*w*.5-tx*w*.25,a[1]+ny*w*.5-ty*w*.25);g.lineTo(a[0]-nx*w*.5+tx*w*.25,a[1]-ny*w*.5+ty*w*.25);g.stroke()}}
function scSeam(g,x0,y0,x1,y1,c,w=2.6,step=17){const l=Math.hypot(x1-x0,y1-y0),n=Math.round(l/step);for(let i=0;i<n;i++){const a=(i+.2)/n,b=(i+.72)/n;line(g,`M${x0+(x1-x0)*a},${y0+(y1-y0)*a+rr(-.8,.8)} L${x0+(x1-x0)*b},${y0+(y1-y0)*b+rr(-.8,.8)}`,w,{c,taper:0,heavy:0})}}
// PNG for files that were PNG before
function scPng(path,c){OUT.push('@@'+path+'\t'+c.toDataURL('image/png').split(',')[1])}
// highlight mask: red is the shape itself, green reaches a little further
function scMask(path,c,x,y,w,h,mw,mh){const a=cv(mw,mh),p=a.getContext('2d');p.drawImage(c,x,y,w,h,0,0,mw,mh);const s=p.getImageData(0,0,mw,mh),b=cv(mw,mh),q=b.getContext('2d');q.filter='blur(3px)';q.drawImage(icTint(a,'#fff'),0,0);const d=q.getImageData(0,0,mw,mh);for(let i=0;i<s.data.length;i+=4){const r=s.data[i+3],e=d.data[i+3];s.data[i]=r>110?255:r;s.data[i+1]=Math.min(255,Math.max(r,e));s.data[i+2]=0;s.data[i+3]=255}q.filter='none';q.putImageData(s,0,0);scPng(path,b)}
