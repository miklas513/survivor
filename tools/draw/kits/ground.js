// Brush-painted seamless ground: colours [base, lights.., darks..], calm long strokes in one direction
function paintGround(g,n,base,tones,o={}){g.fillStyle=base;g.fillRect(0,0,n,n);spread(g,n,o.strokes||260,260,h=>{h.scale(1.5,1.5);dry(h,0,0,rr(70,180),rr(-.2,.14)+(o.ang||0),rr(14,38),tones[R()*tones.length|0],o.al||.22)})}
function pebbles(g,n,count,cols){spread(g,n,count,60,h=>{const k=rr(2,5)|0;for(let j=0;j<k;j++){h.fillStyle=cols[R()*cols.length|0];h.beginPath();h.ellipse(rr(-34,34),rr(-24,24),rr(3,8),rr(2.5,5.5),rr(-1,1),0,7);h.fill()}})}
function paperGrain(g,n){const d=g.getImageData(0,0,n,n);for(let i=0;i<d.data.length;i+=4){const v=(R()-.5)*9;d.data[i]+=v;d.data[i+1]+=v;d.data[i+2]+=v}g.putImageData(d,0,0)}
