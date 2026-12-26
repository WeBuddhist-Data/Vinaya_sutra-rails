use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md'; my @L=<$h>;
for (@ARGV) { my ($l,$w,$n)=split /:/; my $t=$L[$l-1]; chomp $t; $n||=700; $t = $w eq 't' ? substr($t,-$n>-length($t)?-$n:0) : substr($t,0,$n); print "== L$l\n$t\n" }
