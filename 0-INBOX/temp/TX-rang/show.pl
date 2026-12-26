use strict; use warnings; use utf8; binmode STDOUT,':utf8';
# perl show.pl line:phrase ...  -> text around the phrase (all occurrences)
open my $h,'<:utf8','source-snapshot.md' or die; my @L=<$h>; s/[\r\n]+$// for @L;
for (@ARGV) { my $x=$_; utf8::decode($x); my ($l,$p)=split /:/,$x,2; my $t=$L[$l-1]; my $o=-1; my $n=0;
  while (($o=index($t,$p,$o+1))>=0 && $n++<3) { my $f=$o>90?$o-90:0; print "L$l\@$o  ",substr($t,$f,$o-$f),"⟦",substr($t,$o,140),"\n" }
  print "L$l NOT FOUND $p\n" unless $n }
