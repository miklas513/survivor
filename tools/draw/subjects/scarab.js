// Schraubkäfer: beetle whose shell is the head of a huge screw. The thread is its tail.
creature('scarab',{w:460,h:330,foot:[210,270],upm:150,seed:811,lw:1.45,shadow:[1.3,.6],draw:(g,i)=>{const n=8,t=i/n,b=-16-Math.abs(Math.sin(t*TAU*2))*6;
 const legs=(far)=>{for(const k of[0,1,2]){const p=(t+k*.34+(far?.5:0))%1,q=runFoot(p,50,26),x=[-50,6,62][k]+(far?12:0),hip=[x*.8,-44+b],f=[x*1.3+q[0]+(k-1)*14,q[1]-(far?12:0)];const m=[(hip[0]+f[0])/2+(k-1)*22+4,Math.min(hip[1],f[1])+4],c=far?['#5b5f86','#3b3f68']:MD.dark;
  limb(g,hip,m,[f[0],f[1]],far?[8,8,3]:[10,9,4],c[0],c[1],{lw:4.4});}};
 legs(true);legs(false);
 g.save();g.translate(0,b);g.rotate(Math.sin(t*TAU*2)*.04);
 mdPiece(g,[[-62,-84,1],[-108,-82],[-150,-66,1],[-108,-42],[-60,-36,1]],MD.steel,{sh:[-4,-12]});for(const[x,a,z]of[[-78,-86,-38],[-97,-85,-42],[-116,-80,-50]])line(g,`M${x+8},${a-7} L${x-5},${z+7}`,5.5,{taper:0});
 // head with pincers
 const j=Math.sin(t*TAU*2)*.13;
 grp(g,112,-40,0,0,-j,()=>mdPiece(g,[[106,-40],[134,-30],[160,-40],[172,-64,1],[186,-34],[164,-8],[116,-14]],MD.brass,{sh:[-4,-6]}));
 mdPiece(g,[[62,-96],[104,-100],[134,-78],[134,-44],[108,-24],[64,-28]],MD.violet,{lw:5.5,sh:[-8,-10]});
 S(g,mdOval(108,-64,17,16),'#2b2350',null,{lw:3});mdEye(g,110,-63,10);line(g,'M84,-90 L130,-74',7,{taper:0});
 mdTube(g,[[98,-98],[112,-126],[138,-130+j*50]],5,MD.brass,{ink:4});mdBolt(g,140,-130+j*50,4,'#f0c57a');
 // shell: a dome with the slot of a screw
 mdPiece(g,[[-82,-34,1],[-92,-76],[-62,-128],[0,-148],[54,-130],[84,-82],[80,-34,1],[0,-24]],MD.teal,{lw:6.5,sh:[-18,-22],in(h){S(h,mdPath([[-100,-54],[0,-42],[100,-54],[100,-10],[-100,-10]]),'#3d7f86','#2b566f',{lw:3.6});for(const x of[-66,-40,-14,12,38,64])line(h,`M${x},${-46} L${x+2},${-26}`,2.8);dry(h,-34,-108,50,-.6,16,'#bfe6d2',.5)}});
 mdPiece(g,[[-52,-94,1],[34,-128,1],[46,-106,1],[-42,-72,1]],['#24284d','#24284d'],{lw:3.6,wob:1});line(g,'M-38,-78 L42,-110',4,{c:'#86c9bb'});
 mdPiece(g,[[38,-80,1],[62,-86,1],[66,-62,1],[42,-58,1]],MD.brass,{lw:3.4,sh:[-4,-4]});mdBolt(g,46,-74,2.2,INK);mdBolt(g,58,-68,2.2,INK);
 g.restore()}});
