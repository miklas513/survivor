// Der Smutje: a walking ship's stove with a chef's hat
creature('skeleton_warlord',{w:540,h:560,foot:[250,500],upm:128,frames:8,seed:831,lw:1.15,shadow:[2.3,1.1],draw:(g,i)=>foCook(g,{...foWalk(i,8,{step:70,lift:34,hop:10,sway:.06}),cook:14*Math.sin(i/8*TAU)})});
