// Limbs, boots, hands, frame sheets and the output of every picture.
const OUT=[],cv=(w,h)=>{const c=document.createElement('canvas');c.width=w;c.height=h;return c};
const put=(path,c,q=.94)=>OUT.push('@@'+path+'.webp\t'+c.toDataURL('image/webp',q).split(',')[1]);
const note=(path,o)=>OUT.push('@@'+path+'.json\t'+btoa(unescape(encodeURIComponent(JSON.stringify(o)))));
const rot=(x,y,a)=>[x*Math.cos(a)-y*Math.sin(a),x*Math.sin(a)+y*Math.cos(a)];
const TAU=Math.PI*2,PAPER='#efe3c4';
function joint(a,b,l,dir){const dx=b[0]-a[0],dy=b[1]-a[1],d=Math.hypot(dx,dy)||1;l=Math.max(l,d/2+2);const h=Math.sqrt(l*l-d*d/4);return[(a[0]+b[0])/2-dy/d*h*dir,(a[1]+b[1])/2+dx/d*h*dir]}
function limb(g,a,k,b,w,f,s,o){const c=[k[0]*1.45-(a[0]+b[0])*.225,k[1]*1.45-(a[1]+b[1])*.225];const n=(p,q)=>{const x=q[0]-p[0],y=q[1]-p[1],l=Math.hypot(x,y)||1;return[-y/l,x/l]};const n0=n(a,c),n2=n(c,b),n1=n(a,b);const P=(p,m,w)=>`${(p[0]+m[0]*w).toFixed(1)},${(p[1]+m[1]*w).toFixed(1)}`;
 S(g,`M${P(a,n0,w[0])} Q${P(c,n1,w[1])} ${P(b,n2,w[2])} L${P(b,n2,-w[2])} Q${P(c,n1,-w[1])} ${P(a,n0,-w[0])} Z`,f,s,{lw:5,sh:[-4,-7],...o})}
// foot of a running figure at time t (0..1): [x, y, turn]
function runFoot(t,step=178,lift=66){t=(t%1+1)%1;if(t<.45){const k=t/.45;return[step*.46-step*k,4,k>.7?(k-.7)*1.6:-.12*(1-k)]}const k=(t-.45)/.55;return[-step*.54+step*k,4-Math.sin(k*Math.PI)*lift,1.05*(1-k)-.35*k]}
// equipment: LAYER is 'body', 'hat' or a slot; other parts cut holes, so what is in front stays in front
let LAYER='body';
function inLayer(g,name,f){if(LAYER!==name)return;const was=g.globalCompositeOperation;g.globalCompositeOperation='source-over';f();g.globalCompositeOperation=was}
const gear=(g,slot,f)=>inLayer(g,slot,f);
const hat=(g,f)=>inLayer(g,'hat',f);
const ACCENT='#d23cd2',ACCENT_SHADE='#8c288c',TRIM='#3cc83c',TRIM_SHADE='#288628';
const four=v=>Math.ceil(v/4)*4;
function bounds(c){const d=c.getContext('2d').getImageData(0,0,c.width,c.height).data;let a=c.width,b=c.height,e=-1,f=-1;for(let y=0;y<c.height;y++)for(let x=0;x<c.width;x++)if(d[(y*c.width+x)*4+3]>8){if(x<a)a=x;if(x>e)e=x;if(y<b)b=y;if(y>f)f=y}return e<0?null:[a,b,e+1,f+1]}
// draws all frames of one layer and cuts away the empty border that they share
function drawSheet(path,o,layer){const s=o.ppm/o.upm,W=four(o.w*s),H=four(o.h*s),frames=[];let box=null;for(let i=0;i<o.frames;i++){const c=cv(W,H),g=c.getContext('2d',{willReadFrequently:true});LAYER=layer;GB=s;LW=o.lw||1.5;seed=(o.seed||311)+(i%3)*977;part=0;DEF=null;g.globalCompositeOperation=layer==='body'||layer==='hat'?'source-over':'destination-out';if(layer==='hat')g.globalCompositeOperation='destination-out';g.scale(s,s);g.translate(o.foot[0],o.foot[1]);o.draw(g,i);g.globalCompositeOperation='source-over';
  const b=bounds(c);if(b)box=box?[Math.min(box[0],b[0]),Math.min(box[1],b[1]),Math.max(box[2],b[2]),Math.max(box[3],b[3])]:b;frames.push(c)}
 LAYER='body';if(!box)return null;if(box[0]<1||box[1]<1||box[2]>W-1||box[3]>H-1)console.warn('CUT OFF '+path+' '+layer+' '+box+' in '+W+'x'+H);
 const x0=Math.max(0,box[0]-3),y0=Math.max(0,box[1]-3),w=four(box[2]+3-x0),h=four(box[3]+3-y0);let cols=Math.min(o.frames,Math.floor(2048/w))||1;const ideal=Math.ceil(Math.sqrt(o.frames*h/w));cols=Math.max(1,Math.min(cols,Math.max(ideal,1)));const rows=Math.ceil(o.frames/cols),c=cv(w*cols,h*rows),g=c.getContext('2d');
 frames.forEach((f,i)=>g.drawImage(f,x0,y0,w,h,i%cols*w,(i/cols|0)*h,w,h));if(c.width>2048||c.height>2048)console.warn('TOO BIG '+path+' '+c.width+'x'+c.height);put(path,c);
 return{texture:path,cols,rows,rect:[(x0-o.foot[0]*s)/o.ppm,(o.foot[1]*s-y0-h)/o.ppm,w/o.ppm,h/o.ppm]}}
// a living figure. o: w,h,foot (drawing units), upm (units per metre), ppm (pixels per metre), frames, clips, shadow [w,d] in metres, gear [slots], hat true
function creature(id,o){o={ppm:72,frames:8,clips:{walk:[0,8]},shadow:[1.1,.6],...o};const layers={};for(const l of['body',...(o.hat?['hat']:[]),...(o.gear||[])]){const r=drawSheet('creatures/'+id+(l==='body'?'':'_'+l),o,l);if(r)layers[l]=r}
 note('creatures/'+id,{kind:'creature',id,frames:o.frames,clips:o.clips,shadow:o.shadow,faces:o.faces||'right',layers})}
// standing scenery. variants are chosen by place; frames (fps) for moving things
function prop(id,o){o={ppm:64,variants:1,frames:1,fps:0,shadow:[1.2,.7],sway:0,mirror:true,...o};const q={...o,lw:o.lw||1.3,frames:o.variants*o.frames,draw:(g,i)=>{seed=(o.seed||900)+(i/o.frames|0)*77+(i%o.frames%3)*977;part=(i/o.frames|0)*50;o.draw(g,i/o.frames|0,i%o.frames)}};const r=drawSheet('props/'+id,q,'body');
 note('props/'+id,{kind:'prop',id,variants:o.variants,frames:o.frames,fps:o.fps,shadow:o.shadow,sway:o.sway,mirror:o.mirror,layers:{body:r}})}
// a flying thing or an upright effect: always faces the camera. turns: points along its way (draw it pointing right)
function shot(id,o){o={ppm:72,frames:4,fps:12,turns:false,spin:0,glow:0,layer:3,scattered:false,flock:false,...o};const r=drawSheet('shots/'+id,{...o},'body');note('shots/'+id,{kind:'shot',id,frames:o.frames,fps:o.fps,turns:o.turns,spin:o.spin,glow:o.glow,layer:o.layer,scattered:o.scattered,flock:o.flock,layers:{body:r}})}
// something lying on the ground, seen from straight above; foot is the centre, up in the picture is away from the camera
function flat(id,o){o={ppm:64,frames:1,fps:0,...o};const r=drawSheet('flats/'+id,{...o},'body');note('flats/'+id,{kind:'flat',id,frames:o.frames,fps:o.fps,layers:{body:r}})}
// small things on the ground of a level, scattered over pieces of 10 m. items: {w,h,foot,count,flat,draw(g,version)}, versions per item
function cover(id,o){o={ppm:64,upm:163,seed:1400,chunks:4,...o};const s=o.ppm/o.upm,cells=[];let x=0,y=0,row=0;const W=1024;for(const[k,it]of o.items.entries())for(let v=0;v<(it.versions||2);v++){const w=four(it.w*s),h=four(it.h*s);if(x+w>W){x=0;y+=row;row=0}cells.push({x,y,w,h,it,v,k});x+=w;row=Math.max(row,h)}const H=four(y+row),c=cv(W,H),g=c.getContext('2d');
 for(const q of cells){g.save();g.beginPath();g.rect(q.x,q.y,q.w,q.h);g.clip();g.translate(q.x,q.y);g.scale(s,s);g.translate(q.it.foot[0],q.it.foot[1]);LW=1.2;seed=o.seed+q.k*131+q.v*17;part=q.k*20+q.v;DEF=null;q.it.draw(g,q.v);g.restore()}
 put('covers/'+id,c);note('covers/'+id,{kind:'cover',id,chunks:o.chunks,seed:o.seed,items:cells.map(q=>({uv:[q.x/W,q.y/H,q.w/W,q.h/H],rect:[-q.it.foot[0]/o.upm,(q.it.foot[1]-q.it.h)/o.upm,q.it.w/o.upm,q.it.h/o.upm],flat:!!q.it.flat,count:q.it.count/(q.it.versions||2),group:q.it.group||1,item:q.k}))})}
// seamless ground sheet: draw(g,size) is repeated around the border; keep random numbers inside spread()
let WRAP=null;function tile(id,size,draw,q=.9){const c=cv(size,size),g=c.getContext('2d');draw(g,size);put('grounds/'+id,c,q)}
// calls f(x,y) at random places and again on the other side of the border with the same random numbers
function spread(g,size,n,reach,f){for(let i=0;i<n;i++){const x=rr(0,size),y=rr(0,size),s0=seed,p0=part,q0=s2;let s1=seed;for(const dx of[0,-size,size])for(const dy of[0,-size,size]){if(x+dx<-reach||x+dx>size+reach||y+dy<-reach||y+dy>size+reach)continue;seed=s0;part=p0;s2=q0;g.save();g.translate(x+dx,y+dy);f(g,i);g.restore();s1=seed}seed=s1}}
// icon or any free picture with a transparent background
function picture(path,w,h,draw,o={}){const c=cv(w,h),g=c.getContext('2d');LAYER='body';GB=1;LW=o.lw||1.4;seed=o.seed||77;part=0;DEF=null;draw(g,w,h);put(path,c,o.q||.94)}
function finish(){const pre=document.createElement('pre');pre.textContent=OUT.join('\n')+'\n@@END';document.body.appendChild(pre)}
// a turned 3D block for walls, hedges, logs: size [length, height, depth] in metres, pictures in units of 163 per metre.
// side(g,w,h,version) is drawn with the lower left corner at 0,0 and up as minus y; it may reach over the top by "over" metres. top(g,w,d) starts at the far left corner. end(g,d,h) like side
function block(id,o){o={ppm:64,over:.3,seed:2100,...o};const[L,H,D]=o.size,u=163,s=o.ppm/u,w=four(L*o.ppm),h=four((H+o.over)*o.ppm),d=four(D*o.ppm),W=four(w+d+4),T=four(h*2+d+8),c=cv(W,T),g=c.getContext('2d');const piece=(x,y,pw,ph,f,i,ty)=>{g.save();g.beginPath();g.rect(x,y,pw,ph);g.clip();g.translate(x,y+ty);g.scale(s,s);LW=1.3;GB=s;seed=o.seed+i*97;part=i*30;DEF=null;f();g.restore()};
 piece(0,0,w,h,()=>o.side(g,L*u,H*u,0),0,h);piece(0,h+4,w,h,()=>o.side(g,L*u,H*u,1),1,h);piece(0,h*2+8,w,d,()=>o.top(g,L*u,D*u),2,0);piece(w+4,0,d,h,()=>(o.end||o.side)(g,D*u,H*u,2),3,h);
 put('blocks/'+id,c);note('blocks/'+id,{kind:'block',id,size:o.size,over:o.over,shadow:o.shadow??.35,uv:{front:[0,0,w/W,h/T],back:[0,(h+4)/T,w/W,h/T],top:[0,(h*2+8)/T,w/W,d/T],end:[(w+4)/W,0,d/W,h/T]}})}
