use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md'; my @L=<$h>; my %U; open $h,'<:utf8','units.tsv'; while(<$h>){chomp; my @f=split /\t/; $U{$f[0]}=$f[3]}
sub around { my($l,$re)=@_; my $t=$L[$l-1]; chomp $t; my $p=index($t,$re); $p=0 if $p<0; my $s=$p>80?$p-80:0; return ($s?'…':'').substr($t,$s,260) }
for my $a (@ARGV) { my($s,$q,$r)=split /:/,$a; print "== $s $U{$s}\n  quoted L$q: ",around($q,substr($U{$s},0,12)),"\n  placed L$r: ",around($r,substr($U{$s},0,12)),"\n" }
