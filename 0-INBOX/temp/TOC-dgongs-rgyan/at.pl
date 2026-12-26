use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md' or die; my @L=<$h>; s/\s+$// for @L;
for (@ARGV) { my($n,$len)=split /:/; $len||=200; print "== $n: ",substr($L[$n-1],0,$len),(length($L[$n-1])>2*$len?" …… ".substr($L[$n-1],-$len):""),"\n" }
