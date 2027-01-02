#!/usr/bin/env bash
# Draws subjects without a window. Usage: draw.sh <subject file names without .js, or "all"> ; pictures go to assets/drawn/, pictures whose path starts with "assets/" go there
set -uo pipefail
cd "$(dirname "$0")" || exit 1
CHROME=${CHROME:-"/c/Program Files/Google/Chrome/Application/chrome.exe"}
WORK=${DRAW_WORK:-"/g/Coding Projects/star-pirates-work/tmp"}
mkdir -p "$WORK"
draw_one() {
	local name=$1 temp
	temp=$(mktemp -d "$WORK/draw.XXXXXX")
	local kits='' kit
	for kit in kits/*.js; do [ -f "$kit" ] && kits+="<script src=\"$kit\"></script>"; done
	local page=".page_${name//\//_}_$$.html"
	printf '<!DOCTYPE html><html><head><meta charset="utf-8"></head><body><script src="brush.js"></script><script src="rig.js"></script>%s<script src="subjects/%s.js"></script><script>finish()</script></body></html>' "$kits" "$name" >"$page"
	timeout 400 "$CHROME" --headless=new --disable-gpu --enable-logging=stderr --allow-file-access-from-files --user-data-dir="$(cygpath -w "$temp/c")" --virtual-time-budget=100000 --dump-dom "file:///$(pwd -W | sed 's/ /%20/g')/$page" >"$temp/dom.txt" 2>"$temp/err.txt"
	grep CONSOLE "$temp/err.txt" | sed -E 's/.*CONSOLE[^"]*//; s/, source: file.*subjects/ subjects/' | head -12 | sed "s|^|$name: |"
	grep -q '@@END' "$temp/dom.txt" || echo "$name: FAILED, nothing was drawn"
	ROOT=../.. perl -MMIME::Base64 -MFile::Path=make_path -MFile::Basename -ne 'if(/@@([\w\/.-]+)\t(\S+)/){my($n,$d)=($1,$2);$d=~s/<.*//;my $f=$n=~/^assets\//?"$ENV{ROOT}/$n":"$ENV{ROOT}/assets/drawn/$n";make_path(dirname($f));open F,">",$f or die $f;binmode F;print F decode_base64($d);close F;
		if($f=~/drawn\/.*webp$/ && !-e "$f.import"){my $m=$n=~/^pictures/?0:2;my $g="true";open I,">","$f.import";print I "[remap]\n\nimporter=\"texture\"\ntype=\"CompressedTexture2D\"\n\n[params]\n\ncompress/mode=$m\ncompress/high_quality=true\nmipmaps/generate=$g\nprocess/fix_alpha_border=true\ndetect_3d/compress_to=0\n";close I}print "$n "}' "$temp/dom.txt"
	rm -rf "$temp" "$page"
	echo
}
export -f draw_one
export CHROME WORK
if [ "${1:-}" = all ]; then
	mapfile -t names < <(cd subjects && find . -name '*.js' | sed 's|^\./||; s|\.js$||' | sort)
	set -- "${names[@]}"
fi
printf '%s\n' "$@" | xargs -P "${DRAW_JOBS:-4}" -I{} bash -c 'draw_one {}'
