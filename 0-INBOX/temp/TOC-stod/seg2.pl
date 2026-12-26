use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','seg.tsv'; my @s=map{chomp;[split /\t/,$_,2]}<$h>;
for my $a (@ARGV) { my ($l,$to)=split /-/,$a; print "== $a\n"; for (@s) { print "  $_->[0] ",substr($_->[1],0,60),"\n" if $_->[0]>=$l && $_->[0]<=$to && $_->[1]=~/^(?:དང་པོ|གཉིས་པ|གསུམ་པ)|(?:ནི|ལས|ལ)$|གཉིས|གསུམ/ } }
