// Der Ankerhenker: hooded giant with an anchor
creature('executioner',{w:680,h:640,foot:[360,580],upm:132,frames:8,seed:1061,lw:1.15,shadow:[2.6,1.2],draw:(g,i)=>{const P=foWalk(i,8,{step:76,lift:34,hop:11,sway:.06});caHangman(g,{...P,head:P.wave*.05})}});
