use strict; use warnings; use utf8; use File::Copy; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TOC-rang-bshad';
my ($f)=grep { my $p=$_; utf8::decode($p); $p=~/རང་གི་རྣམ་པར་བཤད/ } glob('1-SOURCES/Commentaries/*.md');
copy($f,"$d/source-snapshot.md") unless -e "$d/source-snapshot.md";
open my $h,'<:utf8',"$d/source-snapshot.md" or die; my @L=<$h>; s/[\r\n]+$// for @L;
my $tot=0; $tot+=length for @L; my ($k,$acc,@o)=(0,0); my $start=1;
for my $n (1..@L) { push @o,"L$n\t$L[$n-1]\n" if $L[$n-1]=~/\S/; $acc+=length $L[$n-1];
  if (($acc>=($k+1)*$tot/8 && $k<7) || $n==@L) { $k++; open my $w,'>:utf8',"$d/c$k.txt"; print $w @o; print "c$k lines $start-$n\n"; @o=(); $start=$n+1 } }
