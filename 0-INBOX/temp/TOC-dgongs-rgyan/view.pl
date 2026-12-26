use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my($a,$b)=@ARGV; for my $c (1..8) { open my $h,'<:utf8',"parts/c$c.tsv" or die; while(<$h>){ s/[\r\n]+$//; next unless /\S/; my($ln,$cue,$k,$t,$e,$au,$cnt)=split /\t/; next if $ln<$a||$ln>$b; $t=substr($t,0,60); print "$ln\t$k/$cnt\t$e\t$t\n" } }
