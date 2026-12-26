use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md' or die; my @L=<$h>; s/\x{0F0C}/་/g, s/\s+$// for @L;
for (@ARGV) { my($n,$k)=split /:/; utf8::decode($k); my $l=$L[$n-1]; my $i=0; my $f=0; while (($i=index($l,$k,$i))>=0) { my $s=$i>220?$i-220:0; print "== $n: ",substr($l,$s,($i-$s)+120),"\n"; $f++; $i+=length $k; last if $f>2 } print "== $n: $k not found\n" unless $f }
