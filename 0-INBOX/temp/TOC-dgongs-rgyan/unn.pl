use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md' or die; my @L=<$h>;
for my $c (1..8) { open my $p,'<:utf8',"parts/c$c.tsv" or die; while(<$p>){ s/[\r\n]+$//; next unless /མི་འདུག/; my($ln,$cue,$k)=split /\t/; my $l=$L[$ln-1]; $l=~s/\x{0F0C}/་/g; my $q=$cue; $q=~s/\x{0F0C}/་/g; my $i=index($l,$q); print "c$c $ln k=$k | ", ($i<0?'??':substr($l,$i,70)), "\n" } }
