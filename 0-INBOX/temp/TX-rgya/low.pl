use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub lines { open my $h,'<:utf8',shift or die; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines('source-snapshot.md'); my %U=map { my @f=split /\t/; ($f[0],$f[3]) } lines('units.tsv');
for my $spec (@ARGV) { my($k,$a)=split /:/,$spec; my @R=grep { /\S/ } lines("out-$k.tsv"); for my $i (0..$#R) { my($x,$y,$l,$anc)=split /\t/,$R[$i]; next unless $x eq $a; $l=~s/^L//;
  my $root=join('',map { $U{sprintf('S%04d',$_)} } substr($x,1)..substr($y,1)); $root=~s/\\n/ /g;
  print "== $k $x-$y L$l\n R: ",substr($root,0,150),"\n C: ",substr($L[$l-1],index($L[$l-1],$anc),300),"\n" } }
