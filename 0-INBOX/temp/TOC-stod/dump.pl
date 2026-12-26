use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','seg.tsv'; my %s; while(<$h>){chomp; my($l,$t)=split /\t/,$_,2; push @{$s{$l}},$t}
open $h,'<:utf8','heads.txt'; my %hd; while(<$h>){chomp; /^L(\d+) (\S+) (.*)$/ or next; my($l,$i,$t)=($1,$2,$3); $i=~s/-0$//; $i=~s/^3-2-2-1-1-1-2-2-3-/~/; $hd{$l}="$i $t"}
for my $a (@ARGV) { my ($f,$to)=split /-/,$a; for my $l ($f..$to) { print "H$l $hd{$l}\n" if $hd{$l}; next unless $s{$l} && !$hd{$l};
  my @m=grep{ /^(?:དང་པོ|གཉིས་པ|གསུམ་པ|བཞི་པ|ལྔ་པ)|སྤྱི་དོན|གཞུང་དོན|ལ་(?:གཉིས|གསུམ)|^(?:རྣམ་གཞག|བསླབ་བྱ|དམིགས་བསལ|ལྟུང་མེད|སེལ་བ|ཡན་ལག་གི|ལྟུང་བ་རྣམ)/ } @{$s{$l}}; print " $l ",join(' | ',map{substr($_,0,48)}@m),"\n" if @m } }
