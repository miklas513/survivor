// The port that the player builds up: ground and every building in all its steps. Units 1760 x 960, areas as in data/city/*.tres
const K=1.5,PW=1760,PH=960;GB=K;LW=1;DEF=null;
const big=(f,k=K)=>{const c=cv(PW*k,PH*k),g=c.getContext('2d',{willReadFrequently:true});g.scale(k,k);f(g);return c};
// --- ground ---
seed=3301;part=0;
const ground=big(g=>{
 const q=g.createLinearGradient(0,0,0,PH);q.addColorStop(0,'#3d3780');q.addColorStop(.55,'#574c9c');q.addColorStop(1,'#7c68b0');g.fillStyle=q;g.fillRect(0,0,PW,PH);s2=31;for(let i=0;i<220;i++)dry(g,qq(0,PW),qq(0,PH),qq(150,420),qq(-.12,.06),qq(20,60),i%3?'#2e2a6b':'#8a7bc4',.16);
 for(let i=0;i<150;i++){const x=rr(0,PW),y=rr(0,PH),r=rr(.8,2.2);i%9?icDot(g,x,y,r,'#e9e4ff'):icSpark(g,x,y,r*3.2,'#fff3c4',rr(0,1))}
 const cloud=(x,y,s,c='#8f80c8',hi='#b3a6de')=>icTurned(g,x,y,0,s,()=>{scFill(g,'M-120,16 C-140,-6 -100,-20 -84,-12 C-76,-40 -30,-44 -18,-22 C0,-48 52,-40 54,-14 C80,-28 122,-10 116,12 C60,26 -60,26 -120,16 Z',c,.85);scFill(g,'M-84,-12 C-76,-40 -30,-44 -18,-22 C0,-48 52,-40 54,-14 C40,-26 10,-28 -6,-10 C-24,-24 -56,-26 -84,-12 Z',hi,.8)});
 const islet=(x,y,w,h,f)=>{const a=x-w/2,b=x+w/2;tw(g,`M${a},${y} L${a+w*.1},${y+h*.3} L${a+w*.28},${y+h*.66} L${a+w*.38},${y+h*.56} L${x},${y+h} L${x+w*.1},${y+h*.62} L${x+w*.32},${y+h*.4} L${b},${y} Z`,['#8a7fb0','#57508a'],{lw:3});tw(g,`M${a},${y} C${x-w*.44},${y-w*.13} ${x-w*.16},${y-w*.17} ${x},${y-w*.16} C${x+w*.22},${y-w*.17} ${x+w*.46},${y-w*.1} ${b},${y} C${x+w*.4},${y+w*.06} ${x-w*.38},${y+w*.07} ${a},${y} Z`,[TW.grass,TW.grassDark],{lw:3,sh:[-4,-7]});f()};
 scFill(g,icOval(260,92,58,58),'#ffe9ae',.95);scFill(g,icOval(252,87,44,44),'#fff6d6',.8);for(const[x,y,r]of[[278,78,8],[242,110,7]])scFill(g,icOval(x,y,r,r*.8),'#ecd08c',.9);
 cloud(330,120,1);cloud(1480,80,1.2);cloud(700,70,.9,'#776ab4','#9a8dd0');cloud(1090,120,1,'#776ab4','#9a8dd0');cloud(880,260,1.2,'#776ab4','#9a8dd0');
 islet(90,230,150,86,()=>twTree(g,80,222,.66,1));islet(1660,210,160,90,()=>{twTree(g,1640,202,.62,2);twStone(g,1690,208,.8)});islet(1420,110,0,0,()=>{});
 cloud(40,420,1);cloud(1720,600,1.1);cloud(80,860,1.3);cloud(1690,900,1.2);
 const EDGE='M176,470 C164,380 214,300 290,262 C360,222 470,196 570,204 C640,214 640,300 650,370 C664,440 720,476 800,486 C860,494 930,494 980,484 C1050,470 1078,430 1084,360 C1090,290 1080,216 1150,200 C1250,180 1380,190 1470,232 C1560,270 1610,350 1606,440 C1626,540 1610,640 1560,712 C1500,790 1400,860 1280,872 C1180,890 1080,900 980,906 C880,916 780,914 700,898 C580,888 440,866 340,810 C250,760 190,660 186,570 C180,540 178,500 176,470 Z';
 tw(g,'M200,620 L226,740 L262,736 L300,836 L340,820 L392,910 L440,880 L500,966 L580,906 L650,980 L760,936 L880,990 L970,940 L1060,980 L1120,920 L1190,966 L1260,900 L1340,930 L1390,856 L1450,860 L1500,778 L1550,770 L1590,650 L1600,560 Z',['#8a7fb0','#4d4680'],{lw:4,sh:[-16,-10]});for(const[x,y]of[[300,790],[440,850],[1240,880],[1420,820],[1540,720]])twL(g,`M${x},${y} l12,34`,3);
 const p=scPath(EDGE,2.5);g.save();g.translate(0,11);trace(g,p);g.fillStyle='#5b9496';g.fill();ink(g,p,5.5);g.restore();trace(g,p);g.fillStyle=TW.grass;g.fill();g.save();trace(g,p);g.clip();
 for(const[x,y,a,b]of[[300,440,120,90],[560,840,190,50],[1470,420,130,90],[1050,840,190,50],[760,600,110,50],[1060,560,90,40]])scFill(g,icOval(x,y,a,b*.8),TW.grassDark,.55);
 for(const[x,y,a,b]of[[420,240,150,36],[1320,240,170,36],[260,620,80,60],[1530,600,60,80]])scFill(g,icOval(x,y,a,b*.8),TW.grassLight,.7);
 s2=53;for(let i=0;i<260;i++)dry(g,qq(170,1620),qq(200,900),qq(60,170),qq(-.25,.1),qq(10,26),i%2?'#c9ecd8':'#6ba79f',.2);ink(g,p,13,{c:'#d5f2e0',heavy:0});
 const W=[['M880,470 C884,540 880,580 880,640 C880,760 900,860 906,930',62],['M880,590 C800,570 740,520 660,480 C600,466 560,464 520,460',44],['M880,600 C780,640 700,720 600,742 C540,752 480,750 440,740',44],['M880,590 C960,570 1050,520 1120,470 C1180,446 1220,446 1270,440',44],['M880,600 C980,650 1060,700 1160,730 C1240,752 1300,750 1340,742',44],['M290,420 C270,520 290,620 400,720',30],['M1500,470 C1540,560 1510,660 1440,740',30]];
 for(const[d,w]of W)ink(g,scPath(d,3),w+7,{c:TW.sandDark,heavy:0});scFill(g,icOval(880,594,126,58),TW.sandDark);for(const[d,w]of W)ink(g,scPath(d,3),w,{c:TW.sand,heavy:0});scFill(g,icOval(880,592,118,52),TW.sand);
 for(const[x,y,a,b]of[[524,404,136,52],[496,690,148,62],[886,776,176,66],[1262,404,156,56],[1276,712,168,76]]){scFill(g,icOval(x,y,a+7,b+5),TW.sandDark);scFill(g,icOval(x,y,a,b),TW.sand)}
 for(let i=0;i<120;i++)dry(g,qq(380,1400),qq(420,880),qq(40,110),qq(-.1,.1),qq(6,16),i%2?'#efe0bd':'#b89c86',.2);
 for(let i=0;i<90;i++){const[d]=W[i%7],z=sample(d,8),u=z[(R()*z.length)|0];scFill(g,icOval(u[0]+rr(-20,20),u[1]+rr(-13,13),rr(4,9),rr(2.4,4.5)),i%2?'#c2a98c':'#e9d9b6',.75)}
 g.restore();ink(g,p,4.2);
 // pier of the flagship
 for(const x of[812,944])tw(g,`M${x-7},452 L${x+7},452 L${x+8},540 L${x-8},540 Z`,TW.dark,{lw:2.8,sh:[-4,0]});tw(g,'M816,452 L940,452 L950,548 L806,548 Z',TW.plank,{lw:3.2,sh:[-8,0],in(h){for(let y=462;y<548;y+=14)twL(h,`M800,${y} L956,${y+rr(-2,2)}`,1.8,{taper:0})}});
 for(const[x,y]of[[230,380],[250,560],[330,700],[420,810],[620,850],[700,640],[760,560],[1010,600],[1060,860],[1200,850],[1380,800],[1500,700],[1560,560],[1560,400],[1420,260],[1180,230],[480,240],[340,290],[600,380],[1040,520],[760,720],[1020,720]]){twTuft(g,x,y,rr(.9,1.3));if(R()<.55)twFlower(g,x+rr(18,34),y+rr(-8,10),R()<.5?'#fff3e0':'#e3b3dc')}
 for(const[x,y,s,v]of[[250,400,1,1],[330,300,.8,0],[222,560,.95,2],[280,690,1,1],[470,872,.8,0],[1500,300,.9,1],[1570,450,1,2],[1580,610,.9,0],[1500,800,1,1],[1120,894,.62,0],[610,892,.75,2],[1120,240,.5,1]])twTree(g,x,y,s,v);
 for(const[x,y]of[[700,800],[1060,640],[1340,520],[300,520]])twStone(g,x,y,1);twLamp(g,770,620,1);twLamp(g,986,620,1);twLamp(g,700,450,.9);twLamp(g,1058,450,.9);twBarrel(g,1030,470,.8);twCrate(g,728,478,.8);
 twGlow(g,.8)});
twLights=[];{const c=cv(ground.width,ground.height);c.getContext('2d').drawImage(ground,0,0);put('assets/town/city',c,.9)}

// --- parts ---
const pile=(g,x,y,n,s=1)=>{for(let r=0;r<n;r++)for(let i=0;i<n-r;i++){const a=x+(i+r*.5)*17*s,b=y-r*14*s;tw(g,icOval(a,b,9*s,8*s),['#d5a878','#a87468'],{lw:2.3*s,sh:[-2,-2]});twL(g,`M${a-4*s},${b} q${4*s},${-4*s} ${8*s},0`,1.4)}};
const boards=(g,x,y,w,n)=>{for(let i=0;i<n;i++)tw(g,scRect(x+rr(-3,3),y-i*6-6,w,7,.5),TW.plank,{lw:2,sh:[-3,-1]})};
const bag=(g,x,y,s=1,c=TW.sail)=>icTurned(g,x,y,0,s,()=>tw(g,'M-16,0 C-20,-16 -12,-26 -5,-28 L-8,-35 L8,-35 L5,-28 C14,-25 20,-14 16,0 C6,4 -8,4 -16,0 Z',c,{lw:2.3,sh:[-4,-3]}));
const wheel=(g,x,y,r,n=8)=>{ink(g,wob(sample(icOval(x,y,r,r*.77)),1),r*.24+4,{heavy:0});ink(g,wob(sample(icOval(x,y,r,r*.77)),1),r*.24,{c:'#a8623a',heavy:0});for(let i=0;i<n;i++){const a=i*TAU/n+.2;twL(g,`M${x},${y} L${x+Math.cos(a)*r},${y+Math.sin(a)*r}`,3.4,{taper:0})}tw(g,icOval(x,y,r*.22,r*.18),TW.brass,{lw:2.2})};
const lump=(g,x,y,w,h,c=TW.stone)=>{tw(g,`M${x-w/2},${y} L${x-w*.44},${y-h*.55} L${x-w*.16},${y-h} L${x+w*.18},${y-h*.9} L${x+w*.42},${y-h*.5} L${x+w/2},${y} C${x+w*.2},${y+h*.08} ${x-w*.2},${y+h*.08} ${x-w/2},${y} Z`,c,{lw:3.1,sh:[-w*.1,-h*.12]});twL(g,`M${x-w*.16},${y-h} L${x-w*.05},${y-h*.5} L${x-w*.2},${y-h*.2}`,2);twL(g,`M${x+w*.18},${y-h*.9} L${x+w*.15},${y-h*.55}`,2)};
const hewn=(g,x,y,w=34,h=24)=>{tw(g,`M${x-w/2},${y-h} L${x-w/2+7},${y-h-9} L${x+w/2+7},${y-h-9} L${x+w/2},${y-h} Z`,['#cfcade','#9a93b4'],{lw:2.2});tw(g,`M${x+w/2},${y-h} L${x+w/2+7},${y-h-9} L${x+w/2+7},${y-9} L${x+w/2},${y} Z`,[TW.stone[1],null],{lw:2.2});tw(g,scRect(x-w/2,y-h,w,h,.8),TW.stone,{lw:2.5,sh:[-4,-4]})};
const beam=(g,x0,y0,x1,y1,w=6,c=TW.old)=>{const l=Math.hypot(x1-x0,y1-y0),nx=-(y1-y0)/l*w/2,ny=(x1-x0)/l*w/2;tw(g,`M${x0+nx},${y0+ny} L${x1+nx},${y1+ny} L${x1-nx},${y1-ny} L${x0-nx},${y0-ny} Z`,c,{lw:2.5,sh:[-2,-2]})};
// chimney whose mouth is exactly at x,y
const funnel=(g,x,y,base,w=17,c=TW.iron)=>twPipe(g,x,base,w,base-y-5,c);
const shade=(g,x0,y0,x1,d=46)=>twShade(g,`M${x0+10},${y0} L${x1},${y0} L${x1+d},${y0-26} L${x1+d*.7},${y0-70} L${x1-4},${y0-70} Z`,.4);
// hall: front wall with a roof seen a little from above
const hall=(g,x,y,w,h,r,c,o={})=>{const a=x-w/2,b=x+w/2;shade(g,a,y,b,o.d);tw(g,scRect(a+6,y-h,w-12,h,1),o.wall||TW.plank,{lw:3.2,sh:[-10,0],in(q){if(o.brick){for(let yy=y-h+12;yy<y;yy+=13){twL(q,`M${a},${yy} L${b},${yy}`,1.7,{taper:0});for(let i=0;i<w/24;i++)twL(q,`M${a+i*24+(yy%2?12:0)},${yy} l0,13`,1.4,{taper:0})}}else twBoards(q,a,y-h,w,h,Math.max(5,w/18|0),{up:1})}});if(o.face)o.face();
 tw(g,`M${a-8},${y-h+8} L${a+w*.1},${y-h-r} L${b-w*.1},${y-h-r-2} L${b+8},${y-h+6} C${x+w*.2},${y-h+11} ${x-w*.2},${y-h+4} ${a-8},${y-h+8} Z`,c,{lw:3.4,sh:[-10,-8],in(q){const n=Math.max(3,r/17|0);for(let k=1;k<=n;k++){const yy=y-h+8-(r+8)*(1-k/(n+1));twL(q,`M${a-10},${yy} C${x-20},${yy+3} ${x+20},${yy-3} ${b+10},${yy}`,1.8,{taper:0});for(let i=0;i<w/17;i++)twL(q,`M${a+i*17+(k%2?8:0)},${yy} l${(i*17-w/2)*.04},${r/(n+1)}`,1.5,{taper:0})}}})};
const gate=(g,x,y,w,h)=>{tw(g,scRect(x-w/2,y-h,w,h,.8),TW.dark,{lw:2.8,sh:[-5,-4]});twL(g,`M${x},${y} L${x},${y-h}`,2.2,{taper:0});twL(g,`M${x-w/2+3},${y-3} L${x-3},${y-h+4}`,2,{taper:0});twL(g,`M${x+3},${y-h+4} L${x+w/2-3},${y-3}`,2,{taper:0})};
// empty plot with stakes and rope
const plot=(g,a,x,y,w,h,f)=>{tw(g,`M${x+w*.08},${y+h*.36} L${x+w*.9},${y+h*.33} L${x+w*.96},${y+h*.9} L${x+w*.04},${y+h*.93} Z`,[TW.sand,TW.sandDark],{lw:2.2,sh:[-6,-6]});s2=a;for(let i=0;i<12;i++)dry(g,qq(x+w*.15,x+w*.8),qq(y+h*.45,y+h*.85),qq(30,60),0,8,i%2?'#efe0bd':'#b89c86',.3);const c=[[x+w*.08,y+h*.36],[x+w*.9,y+h*.33],[x+w*.95,y+h*.9],[x+w*.05,y+h*.93]];
 const st=(X,Y)=>tw(g,`M${X-4},${Y+2} L${X-3.5},${Y-24} L${X},${Y-28} L${X+4},${Y-24} L${X+4},${Y+2} Z`,TW.old,{lw:2.2,sh:[-2,0]});scRope(g,`M${c[0]} C${x+w*.3},${y+h*.36-6} ${x+w*.6},${y+h*.34-6} ${c[1][0]},${c[1][1]-17}`.replace(/M([\d.]+),([\d.]+)/,(m,p,q)=>`M${p},${q-17}`),3);st(...c[0]);st(...c[1]);f();scRope(g,`M${c[1][0]},${c[1][1]-17} C${c[1][0]+6},${c[1][1]+16} ${c[2][0]},${c[2][1]-50} ${c[2][0]},${c[2][1]-17}`,3);scRope(g,`M${c[0][0]},${c[0][1]-17} C${c[0][0]-3},${c[0][1]+16} ${c[3][0]},${c[3][1]-50} ${c[3][0]},${c[3][1]-17}`,3);scRope(g,`M${c[3][0]},${c[3][1]-17} C${x+w*.3},${c[3][1]-4} ${x+w*.65},${c[3][1]-5} ${c[2][0]},${c[2][1]-17}`,3);st(...c[2]);st(...c[3])};
const flagPost=(g,x,y,c)=>twFlag(g,x,y,46,c,.62);
// the flagship: o = hull ends, deck height, keel, masts
function ship(g,o){const[a,b,d,k]=[o.a,o.b,o.deck,o.keel],w=b-a,x=(a+b)/2,mast=(m)=>{beam(g,m.x,d+10,m.x,m.top,m.w||9);for(const s of m.sails){const[sy,sw,sh,mark]=s;tw(g,`M${m.x-sw/2},${sy} C${m.x-sw*.2},${sy-7} ${m.x+sw*.2},${sy-7} ${m.x+sw/2},${sy} C${m.x+sw*.56},${sy+sh*.4} ${m.x+sw*.55},${sy+sh*.75} ${m.x+sw*.5},${sy+sh} C${m.x+sw*.2},${sy+sh-10} ${m.x-sw*.2},${sy+sh-10} ${m.x-sw/2},${sy+sh+2} C${m.x-sw*.56},${sy+sh*.7} ${m.x-sw*.56},${sy+sh*.4} ${m.x-sw/2},${sy} Z`,TW.sail,{lw:3.2,sh:[-sw*.07,-9]});if(mark){tw(g,star4(m.x-2,sy+sh*.47,sh*.33,.12),TW.roof2,{lw:2.7,sh:[-4,-4]})}else for(const t of[.35,.65])twL(g,`M${m.x-sw*.46},${sy+sh*t} C${m.x-sw*.2},${sy+sh*t-5} ${m.x+sw*.2},${sy+sh*t-5} ${m.x+sw*.47},${sy+sh*t}`,1.7,{c:'#a98f8c'});tw(g,scRect(m.x-sw/2-8,sy-6,sw+16,6,.6),TW.old,{lw:2.3});if(s[4]){tw(g,scRect(m.x+sw*.22,sy+sh*.5,sw*.16,sh*.2,1),['#d9c3a0','#b1968e'],{lw:1.9})}}twFlag(g,m.x,m.top+4,14,m.flag||TW.roof2,.7)};
 if(o.back)o.back();for(const m of o.masts)mast(m);
 for(const m of o.masts){twL(g,`M${m.x},${m.top+12} L${Math.max(a+20,m.x-w*.24)},${d+8}`,1.8,{taper:0});twL(g,`M${m.x},${m.top+12} L${Math.min(b-20,m.x+w*.24)},${d+8}`,1.8,{taper:0})}
 if(o.house)o.house();
 const H=k-d;tw(g,`M${a},${d-H*.16} L${a+w*.18},${d-H*.12} L${a+w*.2},${d} L${b-w*.2},${d} L${b-w*.17},${d-H*.1} L${b},${d-H*.22} C${b-w*.02},${d+H*.44} ${b-w*.13},${d+H*.86} ${b-w*.27},${k-3} L${a+w*.26},${k} C${a+w*.1},${d+H*.84} ${a+w*.01},${d+H*.4} ${a},${d-H*.16} Z`,TW.wood,{lw:4,sh:[-w*.035,-H*.16],in(q){const n=Math.max(4,H/17|0);for(let i=1;i<n;i++){const y=d+H*i/n;twL(q,`M${a-6},${y-H*.12} C${a+w*.2},${y+3} ${b-w*.2},${y+3} ${b+6},${y-H*.16}`,1.9,{taper:0})}}});
 tw(g,`M${a-3},${d-H*.16-9} L${a+w*.19},${d-H*.12-8} L${a+w*.21},${d-6} L${b-w*.21},${d-6} L${b-w*.18},${d-H*.1-8} L${b+4},${d-H*.22-9} L${b+2},${d-H*.22+3} L${b-w*.16},${d-H*.1+5} L${b-w*.19},${d+6} L${a+w*.19},${d+6} L${a+w*.17},${d-H*.12+5} L${a},${d-H*.16+4} Z`,TW.brass,{lw:2.8,sh:[-3,-4]});
 if(o.band)tw(g,`M${a+w*.03},${d+H*.42} C${a+w*.25},${d+H*.55} ${b-w*.25},${d+H*.55} ${b-w*.035},${d+H*.38} L${b-w*.055},${d+H*.5} C${b-w*.25},${d+H*.67} ${a+w*.25},${d+H*.67} ${a+w*.045},${d+H*.54} Z`,TW.roof2,{lw:2.8,sh:[-4,-5]});
 for(let i=0;i<o.ports;i++){const t=(i+.5)/o.ports;const px=a+w*(.1+.8*t);if(Math.abs(px-x)<w*.07)continue;twWin(g,px,d+H*.27-Math.abs(t-.5)*H*.1,o.pr||14,o.pr||14,{round:1})}
 tw(g,`M${b-4},${d-H*.22-4} C${b+14},${d-H*.3} ${b+14},${d-H*.3-22} ${b+2},${d-H*.3-22} C${b-6},${d-H*.3-12} ${b-14},${d-H*.24} ${b-20},${d-H*.2} Z`,TW.brass,{lw:2.5,sh:[-3,-3]});
 tw(g,`M${x-w*.05},${d+4} L${x+w*.05},${d+4} L${x+w*.062},${k-2} L${x-w*.062},${k-2} Z`,TW.old,{lw:3,sh:[-5,0],in(q){for(let y=d+14;y<k;y+=12)twL(q,`M${x-w*.08},${y} L${x+w*.08},${y}`,1.7,{taper:0})}});if(o.front)o.front()}
// engine on the side of the ship, mouth of its chimney at x,y
const engine=(g,x,y,s=1)=>{funnel(g,x,y,y+34*s,15*s);icTurned(g,x,y+46*s,0,s,()=>{tw(g,'M-30,-14 C-20,-20 20,-20 30,-14 L30,14 C20,20 -20,20 -30,14 Z',TW.brass,{lw:2.9,sh:[-5,-8]});for(const k of[-15,15])twL(g,`M${k},-17 L${k},17`,2.3,{taper:0});tw(g,icOval(0,0,8,7),['#ffe28a','#ffb84a'],{lw:2})});twLight(x,y+46*s,40*s,.35)};

const B={
castle_1:[720,178,298,364,734,170,292,294,146,147,g=>{ship(g,{a:742,b:1000,deck:352,keel:440,ports:6,pr:13,masts:[{x:914,top:200,sails:[[226,124,88,1,1]]}],house(){hall(g,812,350,92,38,28,TW.roof,{d:0,face(){twWin(g,790,332,14,14,{round:1});twDoor(g,832,350,20,30)}});funnel(g,852,266,312,15)}})}],
castle_2:[628,156,463.33,408.67,664,148,436,376,218,188,g=>{ship(g,{a:676,b:1070,deck:344,keel:486,ports:8,pr:15,band:1,masts:[{x:790,top:190,sails:[[216,130,90,0,1]]},{x:918,top:170,w:11,sails:[[196,158,106,1]]}],house(){hall(g,1010,338,92,42,30,TW.roof,{d:0,face(){twWin(g,988,318,14,14);twWin(g,1014,318,14,14)}})},front(){engine(g,732,380,.86);engine(g,1038,386,.0001);engine(g,1061,386,.8)}})}],
castle_3:[602,67.33,513.33,516.67,642,62,482,490,241,245,g=>{ship(g,{a:654,b:1094,deck:336,keel:512,ports:9,pr:17,band:1,back(){funnel(g,854,86,330,22,TW.brass)},masts:[{x:744,top:150,sails:[[176,124,62,0],[246,148,70,0,1]]},{x:1010,top:160,sails:[[186,118,60,0],[254,138,64,0]],flag:TW.roof3},{x:888,top:94,w:12,sails:[[122,130,76,0],[208,176,104,1]]}],house(){hall(g,706,322,74,44,26,TW.roof,{d:0,face(){twWin(g,694,300,14,14);twWin(g,718,300,14,14)}});hall(g,1052,322,70,44,26,TW.roof,{d:0,face(){twWin(g,1040,300,14,14);twWin(g,1064,300,14,14)}})},front(){engine(g,711,393,.86);engine(g,813,419,.8);engine(g,982,422,.8);engine(g,1078,400,.0001);engine(g,1085,400,.72);for(const[x,y]of[[760,468],[1000,466]]){tw(g,star4(x,y,15,0),TW.brass,{lw:2.3})}}})}],
mine_0:[1148,256.67,177.33,121.33,1148,250,186,136,93,68,g=>plot(g,5,1152,258,166,116,()=>{boards(g,1184,346,56,3);twCrate(g,1276,352,.8);tw(g,icOval(1246,318,17,10),['#4a4068','#342c54'],{lw:2.3});beam(g,1232,330,1256,294,4)})],
mine_1:[1128.67,237.33,256.67,201.33,1128,228,226,182,113,91,g=>mine(g,1222,262,414,1)],
mine_2:[1113.33,222.67,273.33,228.67,1110,214,256,216,128,108,g=>mine(g,1210,238,424,2)],
mine_3:[1085.33,206,371.33,308,1080,198,330,254,165,127,g=>mine(g,1196,216,450,3)],
quarry_0:[1166.67,563.33,194,148.67,1162,556,206,164,103,82,g=>plot(g,6,1170,566,182,140,()=>{lump(g,1222,662,50,34);hewn(g,1286,676,30,20);hewn(g,1300,656,26,18);beam(g,1242,684,1268,640,4)})],
quarry_1:[1137.33,534,249.33,191.33,1150,526,246,206,123,103,g=>quarry(g,1)],
quarry_2:[1115.33,498,300.67,253.33,1122,490,300,270,150,135,g=>quarry(g,2)],
quarry_3:[1100,456.67,380.67,384,1106,448,384,360,192,180,g=>quarry(g,3)],
sawmill_0:[380.67,538.67,191.33,144.67,376,532,204,160,102,80,g=>plot(g,7,384,542,180,136,()=>{pile(g,420,654,3);boards(g,484,660,56,4);beam(g,470,640,502,600,4)})],
sawmill_1:[354,539.33,240.67,150,348,532,256,164,128,82,g=>saw(g,1)],
sawmill_2:[341.33,489.33,289.33,279.33,336,482,304,232,152,116,g=>saw(g,2)],
sawmill_3:[315.33,447.33,375.33,343.33,348,440,352,306,176,153,g=>saw(g,3)],
kiln_0:[437.33,276,180.67,124.67,432,270,194,138,97,69,g=>plot(g,8,441,278,170,118,()=>{for(let r=0;r<3;r++)for(let i=0;i<4-r;i++)tw(g,scRect(474+i*17+r*8,362-r*11,16,11,.6),['#b06a60','#7c4460'],{lw:2});twPipe(g,566,368,18,34);tw(g,icOval(566,326,14,7),TW.iron,{lw:2.2})})],
kiln_1:[435.33,290.67,172.67,155.33,430,282,186,116,93,58,g=>kettle(g,1)],
kiln_2:[372,274.67,298.67,192.67,398,266,262,150,131,75,g=>kettle(g,2)],
kiln_3:[356,212,355.33,274,362,204,344,230,172,115,g=>kettle(g,3)],
storehouse_0:[778.67,640,198.67,140.67,774,632,212,158,106,79,g=>plot(g,9,782,644,188,130,()=>{twCrate(g,824,738,.95);twCrate(g,852,744,.8);twBarrel(g,930,738,.9);boards(g,872,730,44,2)})],
storehouse_1:[800,614.67,174.67,263.33,810,608,172,162,86,81,g=>store(g,1)],
storehouse_2:[730,554.67,278,340,772,546,244,246,122,123,g=>store(g,2)],
storehouse_3:[670.67,540.67,386,350.67,714,534,352,320,176,160,g=>store(g,3)]};
// drilling tower; t top, y ground, n step
function mine(g,x,t,y,n){const w=34+n*9,h=y-t;
 if(n>2){hall(g,1366,452,118,64,40,TW.roof3,{d:28,brick:1,wall:TW.stone,face(){gate(g,1386,452,38,44);twWin(g,1336,424,17,17,{round:1})}});funnel(g,1378,311,366,20)}
 if(n>1){hall(g,n>2?1292:1316,y-2,n>2?78:84,46,32,TW.roof2,{d:n>2?0:24,face(){twDoor(g,(n>2?1292:1316)+16,y-2,22,34);twWin(g,(n>2?1292:1316)-18,y-26,14,14)}});}
 twShade(g,`M${x-w+10},${y+4} L${x+w+30},${y+4} L${x+w+62},${y-20} L${x+w},${y-30} Z`,.4);
 tw(g,icOval(x,y-4,w*1.14,17),TW.stone,{lw:3.2,sh:[-6,-5]});tw(g,icOval(x,y-7,w*.84,11),['#2e2750','#231d42'],{lw:2.6});
 // drill
 tw(g,`M${x-5},${t+22} L${x+5},${t+22} L${x+5},${y-54} L${x-5},${y-54} Z`,TW.iron,{lw:2.5,sh:[-3,0]});tw(g,`M${x-19},${y-62} L${x+19},${y-62} L${x+13},${y-32} L${x+2},${y-3} L${x-3},${y-3} L${x-13},${y-32} Z`,TW.brass,{lw:2.9,sh:[-5,0],in(q){for(const k of[-52,-40,-28,-16])twL(q,`M${x-22},${y+k-4} L${x+22},${y+k+5}`,2.4,{taper:0})}});
 for(const s of[-1,1])beam(g,x+s*w*.34,t+14,x+s*w,y-2,8);const at=k=>w*.34+(w*.66)*k;for(const k of n>1?[.2,.46,.74]:[.26,.66]){const Y=t+14+(h-16)*k;beam(g,x-at(k)-4,Y,x+at(k)+4,Y,6);}
 const ks=n>1?[.2,.46,.74]:[.26,.66];for(let i=0;i<ks.length-1;i++){const A=at(ks[i]),C=at(ks[i+1]),y0=t+14+(h-16)*ks[i],y1=t+14+(h-16)*ks[i+1];twL(g,`M${x-A},${y0} L${x+C},${y1}`,3.4,{taper:0,c:'#62465a'});twL(g,`M${x+A},${y0} L${x-C},${y1}`,3.4,{taper:0,c:'#62465a'})}
 tw(g,`M${x-w*.5},${t+18} L${x-w*.4},${t+2} L${x+w*.4},${t+2} L${x+w*.5},${t+18} Z`,TW.roof,{lw:2.9,sh:[-4,-4]});if(n>1)flagPost(g,x-w*.3,t+50,TW.roof2);
 wheel(g,x+w*.1,t+(h)*.36,11+n*2.4,6);twWin(g,x-w*.62,y-56,11,11);
 // ore and carts
 const cart=(X,Y)=>{tw(g,`M${X-20},${Y-24} L${X+20},${Y-24} L${X+15},${Y-4} L${X-15},${Y-4} Z`,TW.iron,{lw:2.6,sh:[-4,-3]});for(const[p,c]of[[-11,'#f0b64a'],[1,'#9a93b4'],[11,'#f0b64a']])tw(g,`M${X+p-8},${Y-23} L${X+p-3},${Y-33} L${X+p+5},${Y-32} L${X+p+8},${Y-23} Z`,[c,null],{lw:2});for(const p of[-9,9])tw(g,icOval(X+p,Y-2,5.5,4.6),TW.dark,{lw:2.2})};
 if(n==1){cart(1306,414);lump(g,1346,418,46,26,['#9a8fb4','#665e90'])}if(n==2){cart(1146,436);twCrate(g,1344,440,.7)}if(n==3){for(const k of[0,7])twL(g,`M1090,${484+k} L1420,${480+k}`,2.6,{taper:0,c:'#5d6590'});cart(1262,486);cart(1326,484);lump(g,1128,478,52,34,['#9a8fb4','#665e90']);twCrate(g,1420,474,.8)}
 twLamp(g,x-w*1.06-(n==1?16:6),y+6,.62)}
// crane that lifts stone blocks
function quarry(g,n){const X=[0,1214,1206,1206][n],Y=[0,706,724,760][n],T=[0,558,524,486][n],L=[0,104,136,176][n];
 if(n>1)lump(g,n>2?1376:1350,n>2?636:690,n>2?170:110,n>2?124:84);else lump(g,1338,704,76,56);if(n>2)lump(g,1300,650,104,74,['#c2bcd2','#8078a8']);
 if(n>2){hall(g,1402,800,118,58,38,TW.roof,{d:20,brick:1,wall:TW.stone,face(){gate(g,1424,800,38,42);twWin(g,1372,774,17,17,{round:1})}});funnel(g,1408,675,722,20)}
 twShade(g,`M${X-30},${Y+4} L${X+44},${Y+4} L${X+84},${Y-22} L${X+36},${Y-32} Z`,.4);
 if(n>1){tw(g,`M${X-44},${Y+4} L${X-38},${Y-26} L${X+38},${Y-26} L${X+44},${Y+4} Z`,TW.stone,{lw:3.1,sh:[-6,-4],in(q){twL(q,`M${X-50},${Y-11} L${X+50},${Y-11}`,1.8,{taper:0});for(let i=0;i<5;i++)twL(q,`M${X-32+i*16},${Y-26+(i%2?15:0)} l0,15`,1.6,{taper:0})}})}
 const by=n>1?Y-24:Y+2;beam(g,X-26,by,X,T+26,7);beam(g,X+26,by,X,T+26,7);beam(g,X,by,X,T+8,10+n);
 // boom with counterweight
 const ex=X+L,ey=T+6;beam(g,X-46-n*6,T+40,ex,ey,9+n);twL(g,`M${X},${T+4} L${ex-6},${ey}`,2.6,{taper:0});twL(g,`M${X},${T+4} L${X-44-n*6},${T+38}`,2.6,{taper:0});tw(g,scRect(X-60-n*7,T+36,26+n*3,22+n*3,1),TW.iron,{lw:2.8,sh:[-4,-4]});tw(g,icOval(X,T+28,7+n,6+n),TW.brass,{lw:2.4});
 const hy=[0,636,640,620][n];twL(g,`M${ex-3},${ey+4} L${ex-3},${hy-32}`,2.6,{taper:0});twL(g,`M${ex-3},${hy-38} L${ex-19},${hy-20}`,2.3,{taper:0});twL(g,`M${ex-3},${hy-38} L${ex+14},${hy-20}`,2.3,{taper:0});hewn(g,ex-3,hy+(n>1?6:2),30+n*3,20+n*3);
 wheel(g,X+2,n>1?Y-52:Y-38,13+n*3,6);
 for(const[a,b]of[[],[[1266,712],[1292,718]],[[1262,736],[1294,742],[1278,718]],[[1268,784],[1306,790],[1286,764],[1324,770]]][n])hewn(g,a,b,30,20);
 if(n>1)twLamp(g,X-62-(n>2?14:0),Y+10,.66);if(n>2){flagPost(g,X,T+18,TW.roof2);hall(g,1150,820,70,40,30,TW.roof3,{d:0,face(){twDoor(g,1164,820,20,30);twWin(g,1138,800,13,13)}});twBarrel(g,1204,826,.75);hewn(g,1346,826,30,20)}else twBarrel(g,n>1?1386:1170,n>1?736:718,.72)}
// saw mill with a round saw
function saw(g,n){const disc=(x,y,r)=>{let d='';for(let i=0;i<22;i++){const a=i/22*TAU,q=i%2?r:r*.8;d+=(i?'L':'M')+(x+Math.cos(a)*q)+','+(y+Math.sin(a)*q*.92)}tw(g,d+'Z',['#dfe4f0','#8f98ba'],{lw:2.7,sh:[-5,-5],wob:.3});tw(g,icOval(x,y,r*.24,r*.2),TW.brass,{lw:2.2})};
 const log=(x,y,l)=>{tw(g,`M${x},${y-20} L${x+l},${y-22} L${x+l},${y} L${x},${y+1} Z`,TW.wood,{lw:2.8,sh:[0,-6]});tw(g,icOval(x,y-9.5,7.5,8.4),['#d5a878','#a87468'],{lw:2.4});twL(g,`M${x+22},${y-13} l${l*.4},-1`,1.7)};
 if(n==1){hall(g,500,662,130,58,42,TW.roof3,{d:28,face(){scFill(g,scRect(452,608,74,54,1),'#2f2850',1);twWin(g,546,634,16,16,{round:1})}});disc(470,646,25);beam(g,394,664,520,662,8);log(396,658,62);pile(g,388,677,2);boards(g,530,684,50,3);return}
 if(n==2){hall(g,500,716,190,80,58,TW.roof3,{d:28,face(){scFill(g,scRect(420,644,100,70,1),'#2f2850',1);twWin(g,556,676,18,18,{round:1});twDoor(g,576,716,22,34)}});disc(450,688,33);beam(g,352,718,520,716,9);log(356,712,84);
  beam(g,540,594,540,506,8);sails(g,540,530,40);pile(g,372,758,3);boards(g,470,758,70,4);twBarrel(g,576,752,.8);twLamp(g,606,760,.7);return}
 hall(g,574,672,150,70,56,TW.roof,{d:36,face(){twWin(g,608,636,18,18);twWin(g,636,636,18,18)}});funnel(g,494,476,584,22);hall(g,476,734,212,92,64,TW.roof3,{d:28,face(){scFill(g,scRect(392,652,110,80,1),'#2f2850',1);twWin(g,528,690,19,19,{round:1});twDoor(g,554,734,24,38)}});disc(428,700,40);beam(g,324,738,504,736,10);log(330,731,94);
 tw(g,'M590,570 L598,500 L626,500 L634,570 Z',TW.plank,{lw:3,sh:[-6,0],in(q){twBoards(q,588,500,48,70,6)}});tw(g,'M590,504 L612,482 L634,503 Z',TW.roof2,{lw:2.8});sails(g,612,516,56);
 pile(g,352,780,3,1.05);boards(g,430,780,88,5);pile(g,584,770,2);twCrate(g,552,780,.9);twBarrel(g,660,712,.9);twLamp(g,648,770,.8)}
function sails(g,x,y,r){for(let i=0;i<4;i++)icTurned(g,x,y,i*Math.PI/2+.5,1,()=>{beam(g,0,0,0,-r,4);tw(g,`M2,${-r*.24} L${r*.3},${-r*.3} L${r*.34},${-r*.98} L2,${-r} Z`,TW.sail,{lw:2.3,sh:[-4,-3]});twL(g,`M2,${-r*.62} L${r*.32},${-r*.64}`,1.6,{taper:0})});tw(g,icOval(x,y,7,6),TW.brass,{lw:2.3})}
// boiler house; mouths of the chimneys at the smoke points
function kettle(g,n){const boiler=(x,y,w,h)=>{tw(g,`M${x-w/2},${y} L${x-w/2},${y-h*.6} C${x-w/2},${y-h*1.08} ${x+w/2},${y-h*1.08} ${x+w/2},${y-h*.6} L${x+w/2},${y} C${x+w*.2},${y+6} ${x-w*.2},${y+6} ${x-w/2},${y} Z`,['#c17a55','#74405a'],{lw:3.3,sh:[-w*.14,-6]});for(const k of[.28,.64])tw(g,`M${x-w/2-2},${y-h*k} C${x-w*.2},${y-h*k+5} ${x+w*.2},${y-h*k+5} ${x+w/2+2},${y-h*k} L${x+w/2+2},${y-h*k+6} C${x+w*.2},${y-h*k+11} ${x-w*.2},${y-h*k+11} ${x-w/2-2},${y-h*k+6} Z`,TW.brass,{lw:2.2});tw(g,`M${x-w*.2},${y-2} C${x-w*.24},${y-h*.24} ${x+w*.24},${y-h*.24} ${x+w*.2},${y-2} Z`,['#ffe28a','#ff9f43'],{lw:2.4,sh:[-2,-4]});twLight(x,y-h*.1,w*1.1,.55,'255,160,70')};
 const br={brick:1,wall:['#b5706a','#744462'],d:24};
 if(n==1){funnel(g,527,307,372,19);hall(g,552,436,84,52,34,TW.roof,{...br,d:8,face(){twDoor(g,568,436,22,36);twWin(g,532,412,14,14)}});boiler(482,436,62,82);twBarrel(g,596,440,.6);return}
 if(n==2){funnel(g,451,325,380,21);funnel(g,544,285,372,23);hall(g,520,452,216,64,48,TW.roof2,{...br,face(){gate(g,574,452,42,46);twWin(g,536,418,17,17,{round:1});twWin(g,608,418,15,15,{round:1})}});boiler(424,454,62,88);boiler(486,458,56,70);twBarrel(g,396,460,.0001);bag(g,532,462,.7,TW.dark);bag(g,384,460,.0001);return}
 funnel(g,464,231,330,24);funnel(g,552,224,330,26);hall(g,530,396,250,70,56,TW.roof,{...br,d:38,face(){}});for(const[x,y]of[[430,307],[517,287],[604,293]])funnel(g,x,y,x==430?380:372,20);hall(g,540,470,270,70,52,TW.roof2,{...br,face(){gate(g,606,470,46,50);twWin(g,562,434,18,18,{round:1});twWin(g,648,434,17,17,{round:1})}});boiler(398,472,68,96);boiler(466,476,64,80);boiler(528,476,52,62);twBarrel(g,690,470,.6)}
// warehouse under a turned hull
function store(g,n){const o=[0,{x:886,y:770,w:136,h:52,r:88},{x:886,y:768,w:210,h:80,r:112},{x:886,y:776,w:280,h:96,r:118}][n],{x,y,w,h,r}=o;shade(g,x-w/2,y,x+w/2,[0,12,10,20][n]);
 if(n>2){hall(g,736,754,104,60,46,TW.roof3,{d:0,face(){twWin(g,718,724,17,17);twWin(g,752,724,17,17)}});hall(g,1000,760,86,62,44,TW.roof2,{d:6,face(){twWin(g,1014,730,17,17)}});funnel(g,886,580,640,22)}
 tw(g,scRect(x-w/2+10,y-h,w-20,h,1),TW.plank,{lw:3.3,sh:[-10,0],in(q){twBoards(q,x-w/2,y-h,w,h,w/16|0,{up:1})}});gate(g,x,y,w*.34,h*.82);for(const s of[-1,1])twWin(g,x+s*w*.32,y-h*.5,13+n*2,13+n*2,{round:1});
 twHullRoof(g,x,y-h+8,w+14,r,n>1?TW.roof:TW.roof3,{patch:n==1});
 // hoist above the gate
 tw(g,`M${x-13-n*3},${y-h-6} L${x-12-n*3},${y-h-34-n*4} L${x+12+n*3},${y-h-34-n*4} L${x+13+n*3},${y-h-6} Z`,TW.dark,{lw:2.8,sh:[-4,-3]});twLight(x,y-h-20,40,.3);if(n>1){beam(g,x+8,y-h-46-n*4,x+54,y-h-50-n*4,7);twL(g,`M${x+50},${y-h-46-n*4} L${x+50},${y-h-8}`,2.3,{taper:0});twCrate(g,x+50,y-h+16,.66)}
 const c=n==1?[[824,790,.9],[846,796,.7]]:n==2?[[778,792,1.05],[806,800,.85],[784,768,.8],[982,796,.9]]:[[700,800,1.1],[732,808,.95],[708,774,.85],[1034,804,1],[1004,812,.85],[760,812,.7]];for(const[a,b,s]of c)twCrate(g,a,b,s);twBarrel(g,n==1?940:956,n==1?792:800,n==1?.8:.95);if(n>1)twBarrel(g,n==2?936:970,n==2?808:814,.85);bag(g,n==1?924:914,n==1?798:812,.9);bag(g,n==1?868:852,n==1?800:814,.8);twLamp(g,n==1?956:n==2?984:1030,n==1?804:n==2?812:822,.7)}

const only=null;for(const id in B){if(only&&!only.includes(id))continue;const b=B[id],[x,y,w,h,hx,hy,hw,hh,mw,mh,f]=b;const sd=900+Object.keys(B).indexOf(id)*77;
 seed=sd;part=0;twLights=[];const c=big(f);const ks=twLights;const W=Math.round(w*1.5),H=Math.round(h*1.5),o=cv(W,H),p=o.getContext('2d');
 // warm light only on the building itself
 const q=c.getContext('2d');q.globalCompositeOperation='source-atop';for(const[a,e,r,al,cc]of ks){const gr=q.createRadialGradient(a,e,0,a,e,r);gr.addColorStop(0,`rgba(${cc},${al*.6})`);gr.addColorStop(1,`rgba(${cc},0)`);q.fillStyle=gr;q.fillRect(a-r,e-r,2*r,2*r)}
 const bd=bounds(c);if(bd&&(bd[0]/K<x||bd[1]/K<y||bd[2]/K>x+w||bd[3]/K>y+h))console.warn('CUT '+id+' '+bd.map(v=>Math.round(v/K))+' area '+[x,y,x+w,y+h].map(Math.round));
 p.drawImage(c,-x*1.5,-y*1.5);put('assets/town/city/'+id,o,.92);
 const m=cv(PW,PH),mg=m.getContext('2d',{willReadFrequently:true});mg.drawImage(c,0,0,PW,PH);const im=mg.getImageData(0,0,PW,PH);for(let i=3;i<im.data.length;i+=4)if(im.data[i]<170)im.data[i]=0;mg.putImageData(im,0,0);scMask('assets/town/city/mask_'+id+'.png',m,hx,hy,hw,hh,mw,mh)}
