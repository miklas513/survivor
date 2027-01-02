use strict; use IO::Socket::INET;
my($dir,$out,$fps)=@ARGV; $fps||=15; my @f=sort glob("'$dir/*.jpg'"); my $n=@f; my $port=18765;
my $s=IO::Socket::INET->new(LocalAddr=>'127.0.0.1',LocalPort=>$port,Listen=>9,ReuseAddr=>1) or die $!;
my $page="<canvas id=c></canvas><script>(async()=>{const a=[];for(let i=0;i<$n;i++){const m=new Image;m.src='/'+i;await m.decode();a.push(m)}c.width=a[0].width;c.height=a[0].height;const g=c.getContext('2d');g.drawImage(a[0],0,0);const r=new MediaRecorder(c.captureStream($fps),{mimeType:'video/webm;codecs=vp9',videoBitsPerSecond:9e6}),p=[];r.ondataavailable=e=>p.push(e.data);r.onstop=()=>fetch('/done',{method:'POST',body:new Blob(p)});r.start();for(const m of a){g.drawImage(m,0,0);await new Promise(q=>setTimeout(q,1000/$fps))}r.stop()})()</script>";
$SIG{ALRM}=sub{die "too slow"}; alarm 100;
while(my $c=$s->accept){binmode $c;my $h='';while(my $l=<$c>){$h.=$l;last if $l=~/^\r\n/}
 if($h=~/^POST/){$h=~/Content-Length: (\d+)/i;my $b;read($c,$b,$1);open F,">",$out;binmode F;print F $b;close F;print $c "HTTP/1.1 200 OK\r\nContent-Length: 0\r\nConnection: close\r\n\r\n";close $c;print "$out ",length $b,"\n";last}
 my($t,$d)=('text/html',$page);if($h=~/^GET \/(\d+) /){open F,$f[$1];binmode F;local $/;$d=<F>;close F;$t='image/jpeg'}
 print $c "HTTP/1.1 200 OK\r\nContent-Type: $t\r\nContent-Length: ".length($d)."\r\nConnection: close\r\n\r\n$d";close $c}
