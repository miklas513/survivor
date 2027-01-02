// Spuktaucher: empty diving suit with a light inside
creature('haunted_armor',{w:560,h:520,foot:[230,470],upm:152,frames:8,seed:1051,lw:1.3,shadow:[1.7,.85],draw:(g,i)=>{const P=foWalk(i,8,{step:58,lift:24,hop:9,sway:.07});caDiver(g,{...P,head:P.wave*.05})}});
