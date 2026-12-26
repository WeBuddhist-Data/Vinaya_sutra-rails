use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my ($f)=grep { my $p=$_; utf8::decode($p); $p=~/རང་གི་རྣམ་པར་བཤད/ } glob('1-SOURCES/Commentaries/*.md');
open my $h,'<:utf8',$f or die; my $n=0;
while(<$h>){ $n++; s/\s+$//; tr/\x{f0c}\x{a0}/\x{f0b} /;
  while (/([^།༎༑༔]{0,110}(?:རྫོགས་(?:སོ|ཏོ|སྷོ)|རྫོགས་པའོ)[^།༎༑]{0,10})/g) { print "$n: $1\n" } }
