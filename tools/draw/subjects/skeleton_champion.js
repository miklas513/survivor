// Bootsmaat: bucket helmet, mop as halberd
creature('skeleton_champion',{w:440,h:520,foot:[200,470],upm:150,frames:8,seed:821,lw:1.3,shadow:[1.6,.8],draw:(g,i)=>foMate(g,{...foWalk(i,8,{step:62,lift:30,hop:9}),head:Math.sin(i/8*TAU+1)*.05})});
