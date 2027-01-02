// Tangghul: drowned sailor with seaweed hair
creature('ghoul',{w:420,h:470,foot:[190,420],upm:165,frames:8,seed:1031,lw:1.4,shadow:[1.3,.65],draw:(g,i)=>{const P=foWalk(i,8,{step:60,lift:22,hop:6,sway:.07});P.rot+=.1;caGhoul(g,{...P,head:P.wave*.08})}});
