// Shared parts of the hole between the stars (shadow_realm): night sky fill, pale torn paper edge, smoke, eyes.
const SHD={night:'#2c2868',deep:'#1d1a48',mid:'#463f94',haze:'#7a4fb0',edge:'#d9d0ff',shell:['#b3a9dc','#756aac'],pink:'#ff8fd0',star:'#fff6df'};
// draws a figure and puts a pale torn edge around its outline, so that dark figures stand out on dark ground
function rimmed(g,w,c,f){const W=g.canvas.width,H=g.canvas.height,a=cv(W,H),h=a.getContext('2d');h.setTransform(g.getTransform());f(h);const b=cv(W,H),k=b.getContext('2d');k.drawImage(a,0,0);k.globalCompositeOperation='source-in';k.fillStyle=c;k.fillRect(0,0,W,H);g.save();g.setTransform(1,0,0,1,0,0);const r=w*GB;for(let i=0;i<14;i++){const q=i/14*TAU;g.drawImage(b,Math.cos(q)*r*(i%3?1:.72),Math.sin(q)*r*(i%2?1:.8))}g.drawImage(a,0,0);g.restore()}
// sky inside a shape: haze clouds and stars that stay where they are. Call it in the "in" part of S
function skyIn(h,x0,y0,x1,y1,n=12,o={}){const W=x1-x0,H=y1-y0;h.save();for(let i=0;i<(o.haze??4);i++)dry(h,qq(x0,x1),qq(y0,y1),W*qq(.5,.9),qq(-1,-.4),H*qq(.14,.3),i%2?SHD.haze:SHD.mid,.55);for(let i=0;i<n;i++){const x=qq(x0,x1),y=qq(y0,y1),r=Q()<.3?qq(7,11):qq(2.4,4.4);h.fillStyle=Q()<.25?'#ffc4ea':SHD.star;if(r>6){trace(h,sample(star4(x,y,r,qq(0,.6)),1));h.fill()}else{h.beginPath();h.arc(x,y,r*.7,0,7);h.fill()}}h.restore()}
// pale eye without a pupil; d is its outline
function ghostEye(g,d,c='#fff4fb',e='#ff8fd0'){const p=wob(sample(d),.8);g.save();g.lineJoin='round';g.strokeStyle=e;g.lineWidth=5;trace(g,p);g.stroke();g.fillStyle=c;g.fill();g.restore()}
