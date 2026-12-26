use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md'; my @L=<$h>; s/\s+\z// for @L; my %U; open $h,'<:utf8','units.tsv'; while(<$h>){chomp; my @f=split /\t/; $U{$f[0]}=$f[3]}
open $h,'<:utf8','ends.txt'; while(<$h>){ /^(S\d+)-\S+ L(\d+) \@(\d+)/ or next; my($s,$n,$o)=($1,$2,$3); my $t=$L[$n-1]; my $p=$o>260?$o-260:0; print "== $s L$n\@$o ROOT: $U{$s}\n  BEFORE: ",substr($t,$p,$o-$p),"\n  AFTER: ",substr($t,$o,260),"\n" unless $s eq 'S0203' }
