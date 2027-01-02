#!/usr/bin/env bash
# One picture of drawn creatures with all layers on top of each other, and as black shapes at phone size. Usage: overview.sh <output png> <bare|gear> <ids...>
cd "$(dirname "$0")/../.." || exit 1
out=$1 mode=$2
shift 2
work=$(mktemp -d "${DRAW_WORK:-${TMPDIR:-/tmp}}/over.XXXXXX")
{
	echo '<body style="margin:0;background:#9fcfbd"><canvas id=c></canvas><script>const D=['
	for id in "$@"; do cat "assets/drawn/creatures/$id.json"; echo ','; done
	echo "];const MODE='$mode',ROOT='file:///$(pwd -W | sed 's/ /%20/g')/assets/drawn/';"
	cat <<'JS'
const load=s=>new Promise(r=>{const i=new Image();i.onload=()=>r(i);i.onerror=()=>r(null);i.src=s});
(async()=>{const P=72,CW=300,CH=230,cols=7;let y=0;const c=document.getElementById('c');const rows=D.map(d=>Math.ceil(d.frames/cols));c.width=CW*cols;c.height=rows.reduce((a,b)=>a+b,0)*CH+D.length*60;const g=c.getContext('2d');g.fillStyle='#9fcfbd';g.fillRect(0,0,c.width,c.height);
for(const[k,d]of D.entries()){const names=MODE==='gear'?['body','boots','chest','amulet','gloves','helmet','weapon']:['body','hat'];const L=[];for(const n of names)if(d.layers[n])L.push([d.layers[n],await load(ROOT+d.layers[n].texture+'.webp')]);
 const draw=(g,i,x,y,p)=>{for(const[l,m]of L){const w=m.width/l.cols,h=m.height/l.rows;g.drawImage(m,i%l.cols*w,(i/l.cols|0)*h,w,h,x+l.rect[0]*p,y-(l.rect[1]+l.rect[3])*p,l.rect[2]*p,l.rect[3]*p)}};
 for(let i=0;i<d.frames;i++)draw(g,i,(i%cols+.5)*CW,y+((i/cols|0)+1)*CH-20,P);y+=rows[k]*CH;
 const s=document.createElement('canvas');s.width=c.width;s.height=60;const q=s.getContext('2d');for(let i=0;i<d.frames;i++)draw(q,i,40+i*72,54,20);q.globalCompositeOperation='source-in';q.fillStyle='#111';q.fillRect(0,0,s.width,60);g.drawImage(s,0,y);y+=60}
document.title='done'})()</script>
JS
} >"$work/p.html"
rows=0
for id in "$@"; do f=$(grep -oE '"frames":[0-9]+' "assets/drawn/creatures/$id.json" | head -1 | cut -d: -f2); rows=$((rows + 230 * ((f + 6) / 7) + 60)); done
timeout 100 "/c/Program Files/Google/Chrome/Application/chrome.exe" --headless=new --disable-gpu --allow-file-access-from-files --hide-scrollbars --user-data-dir="$(cygpath -w "$work/c")" --virtual-time-budget=20000 --window-size=2100,$rows --screenshot="$(cygpath -w "$out")" "file:///$(cygpath -m "$work/p.html" | sed 's/ /%20/g')" >/dev/null 2>&1
rm -rf "$work"
