use strict; use warnings; use utf8; binmode STDOUT,':utf8';
# perl peek.pl 188 347:h:400   (line, h=head|t=tail, chars)
open my $h,'<:utf8','source-snapshot.md' or die; my @L=<$h>; s/[\r\n]+$// for @L;
for (@ARGV) { my ($n,$w,$c)=split /:/; $c//=500; my $t=$L[$n-1]; print "== L$n (",length $t,")\n",(($w//'h') eq 't' && length($t)>$c ? substr($t,-$c) : substr($t,0,$c)),"\n" }
