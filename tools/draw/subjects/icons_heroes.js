// Portraits of heroes and pets. They run the drawing code of the figures themselves, so picture and figure always match.
const FIGURES={mage:[14,-292,.66],knight:[22,-262,.86],rogue:[10,-268,.86],berserker:[20,-262,.72],druid:[14,-280,.7],frost_witch:[14,-286,.72],necromancer:[20,-292,.66],pet_fairy:[6,-290,1.02],pet_fox:[110,-190,1],pet_owl:[14,-338,.92],pet_wolf:[110,-190,1]};
const KEPT={},home=typeof hero==='function'?'':'../../../heroes/tools/draw/';
creature=(id,o)=>{KEPT[id]=o};inLayer=(g,name,f)=>{if(name==='hat')f()};
if(home)for(const k of['bits','hero','pets'])document.write(`<script src="${home}kits/${k}.js"><\/script>`);
document.write('<script>creature=(id,o)=>{KEPT[id]=o};inLayer=(g,name,f)=>{if(name==="hat")f()}<\/script>');
for(const id in FIGURES)document.write(`<script src="${home}subjects/${id}.js"><\/script>`);
document.write('<script>portraits()<\/script>');
function portraits(){for(const id in FIGURES){const o=KEPT[id],[x,y,k]=FIGURES[id];if(!o){console.warn('missing '+id);continue}
 icIcon(id,g=>{g.scale(k,k);g.translate(-x,-y);o.draw(g,0)},{lw:1.35/k**.5,seed:o.seed||311})}}
