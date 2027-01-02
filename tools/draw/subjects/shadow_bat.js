// Flattersegel: a torn sail that flies like a bat
creature('shadow_bat',{w:440,h:380,foot:[220,340],upm:178,frames:8,seed:811,lw:1.5,shadow:[.9,.45],draw:(g,i)=>{const t=i/8*TAU;foSailBat(g,Math.sin(t)*.95+.1,-Math.cos(t)*9)}});
