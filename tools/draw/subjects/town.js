// The main menu: harbour town on a floating island. Positions and sizes of the buildings are those of data/town/*.tres
const K=1.5,PW=1760,PH=960;
function sheetOf(k){const c=cv(PW*k,PH*k),g=c.getContext('2d',{willReadFrequently:true});g.scale(k,k);return[c,g]}
GB=K;LW=1;DEF=null;seed=4711;part=0;
const [town,g]=sheetOf(K);

// --- sky ---
function sky(g){const q=g.createLinearGradient(0,0,0,PH);q.addColorStop(0,'#3d3780');q.addColorStop(.55,'#574c9c');q.addColorStop(1,'#7c68b0');g.fillStyle=q;g.fillRect(0,0,PW,PH);s2=31;for(let i=0;i<220;i++)dry(g,qq(0,PW),qq(0,PH),qq(150,420),qq(-.12,.06),qq(20,60),i%3?'#2e2a6b':'#8a7bc4',.16);for(let i=0;i<150;i++){const x=rr(0,PW),y=rr(0,PH),r=rr(.8,2.2);i%9?icDot(g,x,y,r,'#e9e4ff'):icSpark(g,x,y,r*3.2,'#fff3c4',rr(0,1))}}
function cloud(g,x,y,s,c='#8f80c8',hi='#b3a6de'){icTurned(g,x,y,0,s,()=>{scFill(g,'M-120,16 C-140,-6 -100,-20 -84,-12 C-76,-40 -30,-44 -18,-22 C0,-48 52,-40 54,-14 C80,-28 122,-10 116,12 C60,26 -60,26 -120,16 Z',c,.85);scFill(g,'M-84,-12 C-76,-40 -30,-44 -18,-22 C0,-48 52,-40 54,-14 C40,-26 10,-28 -6,-10 C-24,-24 -56,-26 -84,-12 Z',hi,.8);s2=(x*7|0)+3;for(let i=0;i<5;i++)dry(g,qq(-80,80),qq(-6,16),90,0,10,hi,.35)})}
function isletSide(g,x,y,w,h,c){const a=x-w/2,b=x+w/2;tw(g,`M${a},${y} L${a+w*.1},${y+h*.3} L${a+w*.18},${y+h*.26} L${a+w*.28},${y+h*.66} L${a+w*.38},${y+h*.56} L${x},${y+h} L${x+w*.1},${y+h*.62} L${x+w*.22},${y+h*.68} L${x+w*.32},${y+h*.3} L${x+w*.42},${y+h*.32} L${b},${y} Z`,c||['#8a7fb0','#57508a'],{lw:3,sh:[-w*.08,-4]});for(const k of[-.24,.02,.2])twL(g,`M${x+w*k},${y+h*.18} l${w*.03},${h*.22}`,2)}
function islet(g,x,y,w,h,f,top=[TW.grass,TW.grassDark]){isletSide(g,x,y,w,h);tw(g,`M${x-w/2},${y} C${x-w*.44},${y-w*.13} ${x-w*.16},${y-w*.17} ${x},${y-w*.16} C${x+w*.22},${y-w*.17} ${x+w*.46},${y-w*.1} ${x+w/2},${y} C${x+w*.4},${y+w*.06} ${x-w*.38},${y+w*.07} ${x-w/2},${y} Z`,top,{lw:3,sh:[-4,-7]});if(f)f()}
function farShip(g,x,y,s,flip=1){g.save();g.translate(x,y);g.scale(s*flip,s);tw(g,'M-46,0 C-20,6 30,6 56,-10 C52,14 34,24 10,24 L-24,24 C-38,20 -46,10 -46,0 Z',TW.old,{lw:2.6});twL(g,'M0,2 L0,-62',3,{taper:0});tw(g,'M4,-60 C36,-54 42,-22 36,-6 L4,-8 Z',TW.sail,{lw:2.5});tw(g,'M-4,-52 C-28,-44 -34,-20 -32,-8 L-4,-8 Z',TW.sail,{lw:2.5});for(const k of[-26,-8,10])icDot(g,k,11,2.6,'#ffe28a');g.restore()}

sky(g);
// moon, behind the town
scFill(g,icOval(1560,88,60,60),'#ffe9ae',.95);scFill(g,icOval(1551,82,45,45),'#fff6d6',.8);for(const[x,y,r]of[[1578,70,9],[1540,104,7],[1592,100,6]])scFill(g,icOval(x,y,r,r*.8),'#ecd08c',.9);
cloud(g,1500,128,1.1);cloud(g,240,70,1.2);cloud(g,620,52,.8,'#776ab4','#9a8dd0');cloud(g,1180,60,.9,'#776ab4','#9a8dd0');
islet(g,188,150,190,96,()=>{twTree(g,150,142,.62,1);twHouse(g,212,146,44,26,22,TW.roof2,{round:1});twTuft(g,178,152)});
islet(g,1330,92,130,70,()=>{twTree(g,1322,84,.55);twStone(g,1360,88,.7)});
islet(g,470,104,104,58,()=>{twPipe(g,470,98,12,40);twStone(g,500,98,.6)});
farShip(g,640,140,.62);farShip(g,1204,150,.52,-1);farShip(g,70,330,.7);farShip(g,1716,250,.66,-1);
islet(g,1706,520,150,84,()=>{twTree(g,1690,512,.6,2);twCrate(g,1724,514,.6)});islet(g,42,640,130,80,()=>{twTree(g,40,632,.66,1)});
cloud(g,60,470,1);cloud(g,1690,690,1.1);cloud(g,110,860,1.3);cloud(g,1640,880,1.2);

// --- the island ---
const EDGE='M150,452 C140,372 196,300 268,262 C330,226 420,214 500,222 C560,206 640,214 700,236 C736,262 748,330 800,356 C850,372 930,370 968,350 C1004,320 1000,262 1052,238 C1120,206 1216,196 1300,204 C1400,206 1500,236 1560,296 C1622,350 1640,440 1622,520 C1634,600 1604,690 1540,742 C1490,806 1400,852 1300,850 C1210,870 1110,842 1040,826 C990,812 944,800 896,806 C840,812 790,832 720,842 C620,868 500,862 410,832 C310,806 230,760 196,690 C160,610 152,530 150,452 Z';
{const r=['#8a7fb0','#4d4680'];tw(g,'M176,620 L204,742 L236,740 L262,826 L306,812 L342,902 L396,876 L446,944 L510,900 L572,966 L640,906 L700,930 L742,876 L800,884 L846,852 L900,880 L952,846 L1010,884 L1062,862 L1110,930 L1176,900 L1240,962 L1310,904 L1376,938 L1420,870 L1480,880 L1508,806 L1560,800 L1584,706 L1618,640 L1600,560 L200,560 Z',r,{lw:4,sh:[-16,-10]});for(const[x,y]of[[280,790],[420,880],[560,900],[680,880],[1100,880],[1230,900],[1380,870],[1510,770]])twL(g,`M${x},${y} l12,34 M${x+22},${y-4} l4,20`.split(' M')[0],3)}
{const p=scPath(EDGE,2.5);trace(g,p);g.save();g.translate(0,10);trace(g,p);g.fillStyle='#5b9496';g.fill();ink(g,p,5.5);g.restore();trace(g,p);g.fillStyle=TW.grass;g.fill();
 g.save();trace(g,p);g.clip();s2=53;
 for(const[x,y,a,b]of[[330,440,150,80],[700,660,170,80],[1230,330,170,70],[1420,640,190,110],[520,760,200,60],[1120,620,150,70],[250,620,110,70]])scFill(g,icOval(x,y,a,b*.8),TW.grassDark,.55);
 for(const[x,y,a,b]of[[420,300,160,40],[1080,760,180,40],[1480,420,130,60],[640,560,110,40],[1300,270,170,30]])scFill(g,icOval(x,y,a,b*.8),TW.grassLight,.7);
 for(let i=0;i<260;i++)dry(g,qq(150,1630),qq(200,860),qq(60,170),qq(-.25,.1),qq(10,26),i%2?'#c9ecd8':'#6ba79f',.2);
 ink(g,p,13,{c:'#d5f2e0',heavy:0});
 // ways of sand and planks
 const way=(d,w)=>{const q=scPath(d,3);ink(g,q,w+7,{c:TW.sandDark,heavy:0});};const way2=(d,w)=>ink(g,scPath(d,3),w,{c:TW.sand,heavy:0});
 const W=[['M880,372 C884,430 876,500 880,590 C884,660 888,740 890,830',66],['M880,560 C780,586 640,596 480,604 C400,606 320,560 290,520',46],['M890,566 C1010,548 1140,540 1250,548 C1360,552 1440,520 1500,500',46],['M880,650 C800,700 720,746 600,812',44],['M890,668 C990,710 1100,770 1230,806 C1330,826 1430,800 1480,740',46],['M640,520 C700,540 760,560 860,570',38],['M1070,430 C1070,480 1060,520 1040,552',34],['M1244,500 L1240,550',34],['M360,300 C330,350 320,440 300,520',30],['M1440,330 C1460,400 1480,450 1500,500',30]];
 for(const[d,w]of W)way(d,w);scFill(g,icOval(880,606,158,82),TW.sandDark);for(const[d,w]of W)way2(d,w);scFill(g,icOval(880,604,150,76),TW.sand);
 for(let i=0;i<110;i++)dry(g,qq(700,1060),qq(520,830),qq(40,110),qq(-.1,.1),qq(6,16),i%2?'#efe0bd':'#b89c86',.22);
 // a big faded compass star on the square
 g.save();g.translate(880,690);g.scale(1,.5);scFill(g,star4(0,0,74,0),'#c8ae8a',.8);scFill(g,star4(0,0,46,.78),'#c8ae8a',.8);g.restore();
 // flat stones
 for(let i=0;i<80;i++){const[d]=W[i%5],p=sample(d,8),q=p[(R()*p.length)|0];scFill(g,icOval(q[0]+rr(-22,22),q[1]+rr(-14,14),rr(4,9),rr(2.4,4.5)),i%2?'#c2a98c':'#e9d9b6',.75)}
 g.restore();ink(g,p,4.2)}
for(const[x,y]of[[230,430],[260,560],[300,690],[440,780],[640,830],[760,800],[1010,790],[1140,836],[1290,500],[1390,470],[1570,420],[1590,560],[1490,660],[1400,800],[700,470],[760,380],[1010,500],[640,250],[420,250],[1150,232],[1400,236],[560,640],[330,770],[1060,620],[980,700],[760,650],[450,660]]){twTuft(g,x,y,rr(.9,1.3));if(R()<.55)twFlower(g,x+rr(18,34),y+rr(-8,10),R()<.5?'#fff3e0':'#e3b3dc')}

// --- small things between the big houses ---
twHouse(g,322,322,92,44,42,TW.roof3,{round:1,pipe:[330,253]});
twHouse(g,266,536,86,42,40,TW.roof2,{pipe:[273,484],door:-.01});
twHouse(g,350,706,96,46,42,TW.roof,{round:1,pipe:[343,638]});
twHouse(g,1470,352,92,44,44,TW.roof2,{round:1,pipe:[1461,278]});
twHouse(g,1528,512,86,42,44,TW.roof3,{pipe:[1518,436],door:-10});
twHouse(g,1480,694,96,46,44,TW.roof,{round:1,pipe:[1493,618]});
for(const[x,y,s,v]of[[212,410,.9,1],[408,268,.72,0],[1400,300,.8,1],[1586,404,.85,0],[1592,620,.95,2],[214,640,.95,2],[1054,284,.5,0],[650,252,.62,2]])twTree(g,x,y,s,v);

// --- the eight places ---
const BOXES={city_gate:[738,130,284,290,142,145],forge:[1090,538,254,248,127,124],kennel:[506,550,202,266,101,133],mage_tower:[1156,214,178,286,89,143],market:[574,254,162,258,81,129],notice_board:[778,512,186,124,93,62],tavern:[362,286,248,288,124,144],town_hall:[1012,246,140,180,70,90]};
const PLACES={
// landing stage with the ship
city_gate(g){
 // pier
 for(const[x,y]of[[846,300],[914,300],[842,352],[918,352]])tw(g,`M${x-6},${y-14} L${x+6},${y-15} L${x+7},${y+46} L${x-7},${y+46} Z`,TW.dark,{lw:2.6,sh:[-4,0]});
 tw(g,'M850,262 L910,262 L924,418 L836,418 Z',TW.plank,{lw:3.2,sh:[-8,0],in(q){for(let y=272;y<418;y+=13)twL(q,`M830,${y} L930,${y+rr(-2,2)}`,1.8,{taper:0})}});
 // masts
 for(const[x,h]of[[824,126],[926,108]])tw(g,`M${x-5},250 L${x-3},${258-h} L${x+3},${258-h} L${x+5},250 Z`,TW.old,{lw:2.6,sh:[-4,0]});
 twFlag(g,824,148,12,TW.roof2,.7);
 twL(g,'M824,136 C870,170 950,200 1004,226',1.8,{taper:0});twL(g,'M824,140 C800,170 776,200 758,224',1.8,{taper:0});
 // sails
 tw(g,'M778,150 C806,142 846,142 872,150 C884,176 884,198 874,220 C846,212 806,212 776,222 C766,196 768,172 778,150 Z',TW.sail,{lw:3.2,sh:[-9,-8]});tw(g,star4(824,182,24,.12),TW.roof2,{lw:2.4,sh:[-4,-3]});tw(g,scRect(852,160,16,15,1),['#d9c3a0','#b1968e'],{lw:1.8});for(const k of[0,5,10])twL(g,`M${849},${162+k} l6,-1`,1.5);tw(g,'M770,146 L880,146 L880,151 L770,151 Z',TW.old,{lw:2.2});
 tw(g,'M892,164 C914,156 946,158 964,166 C974,186 972,206 966,224 C942,216 912,216 890,224 C882,204 882,184 892,164 Z',TW.sail,{lw:3.2,sh:[-8,-8]});tw(g,'M884,160 L972,162 L972,167 L884,165 Z',TW.old,{lw:2.2});for(const k of[178,192,206])twL(g,`M892,${k} C914,${k-4} 944,${k-4} 964,${k}`,1.6,{c:'#a98f8c'});
 // hull
 tw(g,'M748,222 L800,226 L806,238 L950,238 L962,226 L1016,214 C1010,262 984,300 940,312 L820,314 C776,304 752,268 748,222 Z',TW.wood,{lw:3.8,sh:[-10,-16],in(q){for(const k of[252,268,284,300])twL(q,`M744,${k-8} C800,${k+3} 950,${k+3} 1014,${k-12}`,1.9,{taper:0})}});
 tw(g,'M746,214 L802,219 L808,232 L950,232 L960,220 L1020,207 L1018,217 L966,230 L956,242 L804,242 L796,229 L747,225 Z',TW.brass,{lw:2.6,sh:[-3,-4]});
 for(const x of[790,826,942,972])twWin(g,x,264-(x>960?4:0),13,13,{round:1});tw(g,'M1008,212 C1022,204 1020,190 1010,188 C1004,196 996,200 992,214 Z',TW.brass,{lw:2.4,sh:[-3,-3]});
 tw(g,'M858,238 L902,238 L908,300 L852,300 Z',TW.old,{lw:2.8,sh:[-5,0],in(q){for(const y of[250,262,274,286])twL(q,`M850,${y} L910,${y}`,1.7,{taper:0})}});
 // lanterns and ropes at the pier
 for(const x of[838,922]){tw(g,`M${x-4},392 L${x-3},346 L${x+3},346 L${x+4},392 Z`,TW.dark,{lw:2.3,sh:[-3,0]});tw(g,`M${x-7},346 L${x+7},346 L${x+6},328 L${x-6},328 Z`,['#ffe28a','#ffb84a'],{lw:2.1,sh:[-3,-3]});tw(g,`M${x-9},328 L${x},319 L${x+9},328 Z`,TW.iron,{lw:2});twLight(x,337,62,.5)}
 scRope(g,'M838,364 C826,384 820,392 806,394',3.4);scRope(g,'M922,364 C934,384 940,392 954,394',3.4);tw(g,'M796,384 C796,378 812,378 812,384 L810,402 L798,402 Z',TW.iron,{lw:2.2});tw(g,'M948,384 C948,378 964,378 964,384 L962,402 L950,402 Z',TW.iron,{lw:2.2})},
// harbour office with a big clock and a signal mast
town_hall(g){
 twShade(g,'M1030,420 L1134,420 L1160,398 L1150,330 L1130,326 Z',.4);
 tw(g,'M1036,344 L1130,342 L1134,422 L1032,424 Z',TW.sail,{sh:[-9,0],in(q){for(const x of[1052,1114])twL(q,`M${x},340 L${x},426`,2.4,{taper:0,c:'#8a6570'});twL(q,'M1030,386 L1136,384',2.4,{taper:0,c:'#8a6570'})}});
 twWin(g,1050,366,15,16);twWin(g,1116,366,15,16);twDoor(g,1083,423,26,36,TW.roof);
 tw(g,'M1022,350 L1046,300 L1122,298 L1146,348 C1110,354 1060,346 1022,350 Z',TW.roof,{lw:3.2,sh:[-9,-7],in(q){for(const y of[314,328,340]){twL(q,`M1020,${y} L1150,${y-1}`,1.8,{taper:0});for(let i=0;i<8;i++)twL(q,`M${1030+i*15+y%9},${y} l1,10`,1.4,{taper:0})}}});
 tw(g,'M1058,316 L1060,272 L1102,270 L1104,314 Z',TW.sail,{lw:2.8,sh:[-6,0]});tw(g,'M1052,276 L1080,250 L1112,274 C1094,280 1070,280 1052,276 Z',TW.roof2,{lw:2.8,sh:[-6,-4]});
 tw(g,icOval(1081,294,15,12),['#fff6d6','#e2cfa6'],{lw:2.6,sh:[-3,-3]});twL(g,'M1081,294 L1081,284',2.2,{taper:0});twL(g,'M1081,294 L1088,297',2.2,{taper:0});twLight(1081,294,34,.3);
 twPipe(g,1122,304,11,36);twFlag(g,1040,306,54,TW.roof3,.8);twCrate(g,1030,426,.7);twBarrel(g,1142,424,.72)},
// observatory
mage_tower(g){
 twShade(g,'M1196,494 L1290,494 L1346,466 L1330,380 L1290,350 Z',.42);
 tw(g,'M1184,492 C1192,450 1196,400 1200,344 L1288,342 C1292,400 1296,450 1306,490 C1268,500 1220,500 1184,492 Z',TW.stone,{lw:3.4,sh:[-14,0],in(q){for(let y=360;y<494;y+=17){twL(q,`M1180,${y} C1220,${y+5} 1270,${y+5} 1310,${y}`,1.8,{taper:0});for(let i=0;i<5;i++)twL(q,`M${1196+i*24+(y%2?10:0)},${y+2} l0,14`,1.5,{taper:0})}}});
 twDoor(g,1244,494,28,42,TW.old);twWin(g,1222,404,17,17,{round:1});twWin(g,1268,418,15,15,{round:1});
 tw(g,'M1186,346 C1220,356 1270,356 1304,344 L1300,328 L1190,330 Z',TW.brass,{lw:2.8,sh:[-5,-5]});
 tw(g,'M1188,332 C1186,276 1214,246 1246,246 C1282,246 1306,278 1302,330 C1270,338 1220,338 1188,332 Z',['#c77d58','#7c4460'],{lw:3.5,sh:[-12,-9],in(q){for(const d of['M1214,340 C1212,300 1226,262 1242,246','M1278,340 C1280,300 1266,262 1248,246','M1186,300 C1220,308 1270,308 1304,298'])twL(q,d,2,{taper:0})}});
 tw(g,'M1232,336 L1230,280 C1236,268 1262,268 1266,280 L1268,336 Z',['#2e2a5e',null],{lw:2.6});icSpark(g,1240,290,4,'#e9e4ff');icSpark(g,1256,318,3,'#e9e4ff');
 g.save();g.translate(1250,302);g.rotate(-.62);tw(g,'M-26,-9 L22,-12 L22,12 L-26,9 Z',TW.brass,{lw:2.8,sh:[0,-8]});tw(g,'M20,-16 L62,-20 L62,20 L20,16 Z',TW.brass,{lw:3,sh:[0,-12]});tw(g,'M58,-23 L70,-23 L70,23 L58,23 Z',TW.iron,{lw:2.6,sh:[-3,-6]});g.restore();
 twLight(1306,258,50,.35,'120,210,255');icSpark(g,1312,232,10,'#c9f8ff');
 twCrate(g,1186,500,.66);twLamp(g,1318,500,.8)},
// captain's cabin: the stern of an old ship, used as a tavern
tavern(g){
 twShade(g,'M392,566 L600,562 L640,520 L628,420 L590,380 Z',.42);
 tw(g,'M404,566 C396,530 384,480 380,430 L592,424 C592,480 582,528 574,564 C520,574 456,574 404,566 Z',TW.wood,{lw:3.8,sh:[-15,-8],in(q){for(const y of[486,508,530,550])twL(q,`M376,${y} C440,${y+7} 540,${y+7} 600,${y-2}`,1.9,{taper:0})}});
 // gallery with windows
 tw(g,'M372,430 C430,440 540,440 602,424 L600,476 C540,488 430,490 378,480 Z',TW.old,{lw:3.2,sh:[-6,-9]});for(let i=0;i<6;i++)twWin(g,404+i*34,457-(i>3?(i-3)*2:0),20,26);
 tw(g,'M370,478 C430,492 540,490 604,472 L604,484 C540,500 430,502 371,490 Z',TW.brass,{lw:2.8,sh:[-3,-5]});tw(g,'M368,424 C430,436 540,434 606,418 L606,431 C540,448 430,448 369,437 Z',TW.brass,{lw:2.8,sh:[-3,-5]});
 twDoor(g,486,568,34,54,TW.roof);twWin(g,436,530,18,18,{round:1});twWin(g,538,528,18,18,{round:1});
 // deck on top with cabin roof
 tw(g,'M376,428 L400,334 L572,328 L600,422 C540,436 430,438 376,428 Z',TW.roof2,{lw:3.6,sh:[-14,-8],in(q){for(const y of[350,370,391,412]){twL(q,`M370,${y} C440,${y+5} 540,${y+4} 606,${y-4}`,1.9,{taper:0});for(let i=0;i<12;i++)twL(q,`M${380+i*19+y%11},${y} l${(i-6)*.5},17`,1.5,{taper:0})}}});
 tw(g,scRect(428,366,24,19,1.6),TW.sail,{lw:2});for(const k of[0,6,12])twL(g,`M424,${370+k} l7,-1`,1.5);
 tw(g,'M394,338 L400,318 L574,312 L580,332 C520,340 450,342 394,338 Z',TW.wood,{lw:3,sh:[-5,-6]});for(let i=0;i<9;i++)tw(g,`M${404+i*20},321 L${404+i*20},304 L${410+i*20},304 L${410+i*20},321 Z`,TW.plank,{lw:1.9,sh:[-2,0]});tw(g,'M396,306 L582,299 L582,306 L396,313 Z',TW.plank,{lw:2.3,sh:[0,-3]});
 twPipe(g,518,332,16,24);
 // lantern and sign: a mug
 tw(g,'M468,312 L484,311 L482,290 L470,290 Z',['#ffe28a','#ffb84a'],{lw:2.3,sh:[-3,-3]});tw(g,'M465,291 L476,281 L487,290 Z',TW.iron,{lw:2.1});twLight(476,302,52,.45);
 twBarrel(g,398,576,.95);twBarrel(g,424,580,.8);twCrate(g,566,576,.85);twL(g,'M592,496 L612,494',3,{taper:0});tw(g,'M594,498 L612,497 L611,522 L595,523 Z',TW.brass,{lw:2.3,sh:[-3,-3]});twL(g,'M612,502 C619,502 619,516 611,516',2.6,{taper:0})},
// black market under a turned boat
market(g){
 twShade(g,'M604,506 L730,504 L756,474 L736,400 L706,372 Z',.4);
 tw(g,'M604,376 L708,374 L704,452 L608,454 Z',['#3b3560','#2a264e'],{lw:2.6});twLight(656,420,70,.45);
 twHullRoof(g,655,380,150,104,TW.roof,{patch:1});
 tw(g,'M590,376 L602,372 L606,466 L594,466 Z',TW.old,{lw:2.5,sh:[-3,0]});tw(g,'M710,372 L722,375 L718,466 L706,466 Z',TW.old,{lw:2.5,sh:[-3,0]});
 twL(g,'M634,384 L634,394',2);tw(g,'M627,394 L641,394 L639,410 L629,410 Z',['#ffe28a','#ffb84a'],{lw:2,sh:[-2,-2]});twL(g,'M682,384 L682,392',2);tw(g,'M675,392 L689,392 L687,408 L677,408 Z',['#ffe28a','#ffb84a'],{lw:2,sh:[-2,-2]});
 // awning in stripes
 const aw=(x,w,y,c)=>{for(let i=0;i<5;i++){const a=x+w*i/5,b=x+w*(i+1)/5,m=(a+b)/2;tw(g,`M${a+(m-a)*.3+2},${y-26} L${b-(b-m)*.3+2},${y-26} L${b},${y} C${m+4},${y+10} ${m-4},${y+10} ${a},${y} Z`,i%2?TW.sail:c,{lw:2.1,sh:[-3,-4]})}};
 tw(g,'M586,470 L652,470 L652,496 L588,498 Z',TW.wood,{lw:2.6});tw(g,'M662,470 L728,468 L726,496 L662,496 Z',TW.wood,{lw:2.6});for(const[x,c]of[[598,'#d8526b'],[612,'#ffc93c'],[626,'#86c07a'],[640,'#d8526b'],[674,'#9a78e0'],[690,'#ffc93c'],[706,'#5fc9e8'],[718,'#9a78e0']])tw(g,icOval(x,466,7,6),[c,c],{lw:2});
 aw(580,74,444,TW.roof2);aw(658,76,442,TW.roof3);
 twCrate(g,592,510,.66);twBarrel(g,722,510,.72)},
// wall of wanted posters
notice_board(g){
 twShade(g,'M792,632 L950,632 L976,612 L956,584 Z',.4);for(const x of[796,942])tw(g,`M${x-6},634 L${x-5},540 L${x+5},540 L${x+6},634 Z`,TW.old,{lw:2.8,sh:[-4,0]});
 tw(g,'M788,546 L952,543 L954,620 L786,622 Z',TW.wood,{lw:3.4,sh:[-7,-6],in(q){for(const y of[562,581,600])twL(q,`M784,${y} L956,${y-2}`,1.9,{taper:0})}});
 const face=(x,y,w,h,a,k)=>icTurned(g,x,y,a,1,()=>{tw(g,scRect(-w/2,-h/2,w,h,.9),['#f6ead0','#d3bd9c'],{lw:2,sh:[-2,-3]});if(k<3){tw(g,icOval(0,-3,w*.24,h*.19),[['#e0b08c','#b0dcc0','#c9b6e8'][k],null],{lw:1.7});icDot(g,-3,-4,1.3);icDot(g,3,-4,1.3);if(k==0)tw(g,`M${-w*.34},-8 C-6,-20 6,-20 ${w*.34},-8 Z`,TW.roof,{lw:1.6});if(k==1)twL(g,`M${-w*.28},-5 L${w*.28},-3`,2.4,{taper:0});if(k==2)for(const s of[-1,1])twL(g,`M${s*4},-10 L${s*8},-16`,2,{taper:0})}else icSpark(g,0,-3,7,'#c8524e',.1);for(const u of[.24,.36])twL(g,`M${-w*.3},${h*u} L${w*.3},${h*u}`,1.5);icDot(g,0,-h*.43,1.8,'#c8524e')});
 face(812,576,28,38,-.05,0);face(845,572,26,34,.06,3);face(878,578,32,42,-.03,1);face(911,572,26,34,.07,2);face(937,580,20,30,-.08,3);
 tw(g,'M774,548 L796,520 L946,517 L966,544 C900,552 840,544 774,548 Z',TW.roof3,{lw:3.1,sh:[-7,-6],in(q){for(const y of[530,540])twL(q,`M772,${y} L968,${y-2}`,1.7,{taper:0});for(let i=0;i<12;i++)twL(q,`M${790+i*15},${530} l${(i-6)*.4},12`,1.4,{taper:0})}});
 for(const x of[790,950]){tw(g,`M${x-6},560 L${x+6},560 L${x+5},546 L${x-5},546 Z`,['#ffe28a','#ffb84a'],{lw:1.9});twLight(x,553,46,.4)}},
// pen for the animals: an upturned hull with a fence
kennel(g){
 twShade(g,'M540,760 L690,752 L730,716 L712,650 L676,620 Z',.42);
 tw(g,'M528,680 L680,676 L676,764 L532,768 Z',TW.plank,{lw:3,sh:[-9,0],in(q){twBoards(q,526,676,156,94,9,{up:1})}});
 tw(g,'M572,768 L574,706 C584,684 630,684 640,706 L642,766 Z',['#2c2856','#211e46'],{lw:3});for(const[x,y]of[[594,724],[620,738]])for(const k of[-5,5])tw(g,icOval(x+k,y,2.6,3.1),['#ffd75a',null],{lw:1.2});twLight(606,752,62,.3);
 twHullRoof(g,604,686,196,122,TW.roof3,{patch:1});
 tw(g,'M590,646 C590,632 618,632 618,646 C618,660 590,660 590,646 Z',TW.brass,{lw:2.4});for(const[x,y,r]of[[604,650,4.4],[598,643,2.2],[604,640,2.2],[610,643,2.2]])icDot(g,x,y,r,'#5a3a50');
 tw(g,'M646,770 C650,750 690,746 700,768 C690,782 656,782 646,770 Z',['#e8c36a','#b88a58'],{lw:2.6});for(const[a,b]of[[656,760],[672,756],[688,764]])twL(g,`M${a},${b} l6,8`,1.6);
 twFence(g,510,800,584,812,5);twFence(g,632,812,700,800,5);
 tw(g,'M526,790 L566,792 L560,804 L532,803 Z',TW.iron,{lw:2.3,sh:[-3,-3]});tw(g,'M534,790 C540,784 554,784 558,791 Z',['#5fc9e8',null],{lw:1.8})},
// smithy of the ships: boiler, chimney and open fire
forge(g){
 twShade(g,'M1120,786 L1330,782 L1368,744 L1350,650 L1310,610 Z',.42);
 twPipe(g,1232,640,26,66);
 tw(g,'M1214,662 L1326,658 L1328,780 L1216,784 Z',TW.stone,{lw:3.2,sh:[-11,0],in(q){for(let y=674;y<784;y+=15){twL(q,`M1210,${y} L1332,${y}`,1.8,{taper:0});for(let i=0;i<5;i++)twL(q,`M${1222+i*26+(y%2?12:0)},${y} l0,15`,1.5,{taper:0})}}});
 tw(g,'M1200,672 L1228,606 L1314,602 L1342,666 C1300,676 1240,668 1200,672 Z',TW.roof2,{lw:3.5,sh:[-11,-8],in(q){for(const y of[624,642,658]){twL(q,`M1196,${y} L1346,${y-2}`,1.8,{taper:0});for(let i=0;i<9;i++)twL(q,`M${1206+i*16+y%9},${y} l1,14`,1.5,{taper:0})}}});
 twWin(g,1298,706,20,20);tw(g,'M1236,784 L1238,732 L1270,731 L1272,783 Z',TW.old,{lw:2.6,sh:[-4,0]});icDot(g,1264,758,2.2,'#ffc93c');
 // open workshop
 tw(g,'M1108,686 L1212,682 L1212,776 L1108,778 Z',['#3b3056','#2a2346'],{lw:2.8});
 tw(g,'M1126,776 L1128,706 C1136,690 1172,690 1180,704 L1182,774 Z',TW.iron,{lw:3,sh:[-7,-4]});tw(g,'M1136,740 C1136,716 1172,714 1172,740 C1172,754 1136,756 1136,740 Z',['#ffe28a','#ff9f43'],{lw:2.8,sh:[-3,-5]});for(const x of[1146,1155,1164])twL(g,`M${x},724 L${x},750`,2,{taper:0});twLight(1154,736,84,.62,'255,160,70');
 tw(g,'M1094,692 L1120,640 L1220,636 L1228,686 C1190,694 1130,688 1094,692 Z',TW.roof,{lw:3.4,sh:[-9,-8],in(q){for(const y of[654,672])twL(q,`M1090,${y} L1234,${y-2}`,1.8,{taper:0});for(let i=0;i<9;i++)twL(q,`M${1108+i*14},${654} l${(i-4)},18`,1.5,{taper:0})}});
 for(const x of[1108,1206])tw(g,`M${x-5},776 L${x-4},690 L${x+4},690 L${x+5},776 Z`,TW.old,{lw:2.5,sh:[-3,0]});
 tw(g,'M1182,772 L1184,758 L1178,750 L1210,748 L1204,758 L1206,770 Z',TW.iron,{lw:2.5,sh:[-3,-3]});tw(g,'M1318,640 C1340,640 1342,668 1332,700 L1322,700 C1330,670 1328,654 1316,652 Z',TW.brass,{lw:2.5,sh:[-3,0]});
 twBarrel(g,1322,792,.8);twCrate(g,1100,786,.72)}};
const ORDER=['city_gate','town_hall','market','mage_tower','tavern','notice_board','forge','kennel'];
twTree(g,1368,520,.9,0);twLamp(g,790,486,1);twLamp(g,980,486,1);
for(const id of ORDER){const s0=seed,p0=part,keep=twLights.length;PLACES[id](g);
 const was=[seed,part];seed=s0;part=p0;const[c,h]=sheetOf(1);const at0=twLights.length;PLACES[id](h);twLights.length=at0;
 // shadows on the ground do not belong to the shape
 const[x,y,w,ht,mw,mh]=BOXES[id];{const d=h.getImageData(x,y,w,ht);for(let i=3;i<d.data.length;i+=4)if(d.data[i]<200)d.data[i]=0;h.putImageData(d,x,y)}
 const used=bounds(c);if(used&&(used[0]<x+4||used[1]<y+4||used[2]>x+w-4||used[3]>y+ht-4))console.warn('MASK '+id+' '+used+' box '+[x,y,x+w,y+ht]);
 scMask('assets/town/place_'+id+'.png',c,x,y,w,ht,mw,mh);[seed,part]=was}
// --- things in front ---
twLamp(g,742,640,1);twLamp(g,1076,668,1);twLamp(g,1052,770,.95);twLamp(g,716,770,.95);
twCrate(g,1040,500,.8);twBarrel(g,1064,504,.8);twCrate(g,760,452,.8);twBarrel(g,1392,724,.9);twCrate(g,1420,734,.85);twStone(g,980,760,.9);twStone(g,470,806,1);twStone(g,1556,640,1);twStone(g,232,470,.9);
// anchor on the square as a monument
icTurned(g,1010,584,.06,.62,()=>{twShade(g,'M-20,46 C10,36 70,42 84,52 C50,66 0,62 -20,46 Z');tw(g,'M-6,-40 L8,-40 L10,40 C26,38 42,24 44,4 L34,10 L48,-16 L60,8 L52,8 C50,40 28,60 2,62 C-26,60 -46,40 -48,8 L-58,10 L-46,-16 L-34,8 L-42,6 C-38,26 -24,38 -8,40 Z',TW.iron,{lw:4,sh:[-5,-5]});tw(g,'M-26,-30 L28,-32 L28,-20 L-26,-18 Z',TW.old,{lw:3.4});ink(g,wob(sample(icOval(1,-52,12,10)),.6),9);ink(g,wob(sample(icOval(1,-52,12,10)),.6),4,{c:'#9aa3bf'})});
twTree(g,330,812,1,1);twTree(g,1380,838,1.05,2);twTree(g,740,838,.8,0);twTree(g,1540,760,.8,1);
// bridge to the south
{tw(g,'M852,798 L936,798 L954,962 L838,962 Z',TW.plank,{lw:3.4,sh:[-9,0],in(q){for(let y=808;y<962;y+=14)twL(q,`M830,${y} L960,${y+rr(-2,2)}`,1.9,{taper:0})}});for(const[x,y]of[[848,806],[940,806],[840,880],[950,880],[834,950],[956,950]])tw(g,`M${x-5},${y+8} L${x-4},${y-26} L${x+4},${y-26} L${x+5},${y+8} Z`,TW.dark,{lw:2.5,sh:[-3,0]});for(const s of[-1,1])scRope(g,`M${894+s*46},784 C${894+s*52},826 ${894+s*53},830 ${894+s*55},858 C${894+s*58},894 ${894+s*59},900 ${894+s*61},930`,4)}
// stairs of cannon balls, ropes and a cannon at the edge
icTurned(g,1236,838,0,.9,()=>{twShade(g,'M-30,8 C0,0 60,4 74,12 C40,24 -10,22 -30,8 Z');tw(g,'M-34,2 C-36,-14 -20,-20 -6,-20 L42,-16 L44,-2 L-4,6 C-18,8 -30,8 -34,2 Z',TW.iron,{lw:2.8,sh:[-4,-6]});tw(g,icOval(-6,8,11,9),TW.old,{lw:2.6})});
twGlow(g,.85);
{const c=cv(town.width,town.height),h=c.getContext('2d');h.drawImage(town,0,0);put('assets/town/town',c,.9)}
// only the light of lamps and windows, on black
{const c=cv(1320,720),h=c.getContext('2d');h.fillStyle='#000';h.fillRect(0,0,1320,720);h.scale(.75,.75);twGlow(h,.95);put('assets/town/town_light',c,.9)}
// two people walking, seen from the side
function walker(path,coat,hat,k){const c=cv(66,92),g=c.getContext('2d');GB=1;LW=1;g.translate(33,82);tw(g,'M-9,0 L-8,-20 L0,-20 L2,0 Z',TW.dark,{lw:2.4});tw(g,'M3,-1 L2,-20 L10,-20 L14,-2 L18,1 L4,1 Z',TW.dark,{lw:2.4});tw(g,'M-14,-12 C-16,-34 -12,-46 0,-48 C12,-46 14,-32 13,-12 C4,-8 -6,-8 -14,-12 Z',coat,{lw:2.8,sh:[-5,-4]});tw(g,icOval(2,-54,9,9),['#f4cbaa','#c48792'],{lw:2.4});if(k)tw(g,'M-20,-58 C-10,-64 14,-64 24,-58 C16,-70 12,-76 2,-76 C-8,-76 -12,-68 -20,-58 Z',hat,{lw:2.6,sh:[-4,-4]});else{tw(g,'M-10,-56 C-10,-70 12,-72 13,-58 Z',hat,{lw:2.6,sh:[-3,-3]});tw(g,'M-9,-60 L-20,-54 L-16,-62 L-22,-66 L-9,-64 Z',hat,{lw:2})}tw(g,'M-4,-42 C2,-34 8,-30 16,-30 L15,-24 C4,-24 -4,-30 -8,-38 Z',coat,{lw:2.3});if(k)twL(g,'M17,-44 L19,0',3,{taper:0});else tw(g,'M-24,-44 C-26,-28 -12,-26 -10,-34 C-8,-46 -20,-50 -24,-44 Z',TW.sail,{lw:2.3});scPng(path,c)}
walker('assets/town/walker_1.png',TW.roof2,TW.roof,1);walker('assets/town/walker_2.png',TW.roof3,TW.roof2,0);
