use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md'; my @L=<$h>; my %U; open $h,'<:utf8','units.tsv'; while(<$h>){chomp; my @f=split /\t/; $U{$f[0]}=$f[3]}
my @R; for my $k ('A'..'H') { open $h,'<:utf8',"out-$k.tsv"; while(<$h>){ chomp; push @R,[split /\t/] if /\S/ } }
for (my $i=61;$i<@R;$i+=137) { my($a,$b,$l,$anc,$c)=@{$R[$i]}; $l=~s/^L//; my $root=join('',map { $U{sprintf('S%04d',$_)} } substr($a,1)..substr($b,1)); $root=~s/\\n/ /g;
  my $t=$L[$l-1]; chomp $t; my $p=index($t,$anc); print "== $a-$b L$l\n R: ",substr($root,0,170),"\n C: ",substr($t,$p,300),"\n" }
