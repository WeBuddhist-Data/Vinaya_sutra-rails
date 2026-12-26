use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','seg.tsv'; my @s=map{chomp;[split /\t/,$_,2]}<$h>;
for my $l (@ARGV) { my ($i)=grep{$s[$_][0]==$l && $s[$_][1]=~/ལ་(?:གཉིས|དྲུག)/} 0..$#s; next unless defined $i; print "== L$l: $s[$i][1]\n";
  my $c=0; for my $j ($i+1..$i+80) { last if $j>$#s; my $t=$s[$j][1]; if ($t=~/^(?:དང་པོ|གཉིས་པ|གསུམ་པ)|སྤྱི་དོན|གཞུང་དོན|^ཡན་ལག་གི|^རྣམ་གཞག|^བསླབ་བྱ/) { print "   L$s[$j][0] ",substr($t,0,70),"\n"; last if ++$c>=4 } } }
