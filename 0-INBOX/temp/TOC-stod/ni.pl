use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','seg.tsv'; my %s; while(<$h>){chomp; my($l,$t)=split /\t/,$_,2; push @{$s{$l}},$t}
open $h,'<:utf8','heads.txt'; my %hd; while(<$h>){chomp; /^L(\d+) (\S+) (.*)$/ or next; my($l,$i,$t)=($1,$2,$3); $i=~s/-0$//; $i=~s/^3-2-2-1-1-1-2-2-3-/~/; $hd{$l}="$i $t"}
for my $a (@ARGV) { my ($f,$to)=split /-/,$a; for my $l ($f..$to) { if($hd{$l}){print "H$l $hd{$l}\n"; next}
  my @m=grep{ /(?:ནི|ལས)$|ལ་(?:གཉིས|གསུམ)|^(?:དང་པོ|གཉིས་པ|གསུམ་པ)|སྤྱི་དོན/ && !/ཡན་ལག་ལ་བཞི/ } @{$s{$l}||[]}; print " $l ",join(' | ',map{length>60?"…".substr($_,-60):$_}@m),"\n" if @m } }
