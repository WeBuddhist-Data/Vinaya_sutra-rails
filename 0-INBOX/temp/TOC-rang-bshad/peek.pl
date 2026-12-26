use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md' or die; my @L=<$h>; s/[\r\n]+$// for @L;
for (@ARGV) { my ($n,$w)=split /:/; my $s=$L[$n-1]; next unless $s=~/\S/; $w||='t';
  if (length($s)<=600) { print "L$n $s\n" } elsif ($w eq 'h') { print "L$n ",substr($s,0,400),"\n" } else { print "L$n ",substr($s,0,200)," …… ",substr($s,-350),"\n" } }
