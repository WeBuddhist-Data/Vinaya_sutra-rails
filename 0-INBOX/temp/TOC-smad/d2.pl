use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','seg.tsv'; my %s; while(<$h>){chomp; my($l,$t)=split /\t/,$_,2; push @{$s{$l}},$t}
open $h,'<:utf8','heads.txt'; my %hd; while(<$h>){chomp; /^L(\d+) (\S+) (.*)$/ or next; my($l,$i,$t)=($1,$2,$3); my @a=split/-/,$i; $hd{$l}=("." x (@a-2))." $t"}
for my $a (@ARGV) { my ($f,$to)=split /-/,$a; for my $l ($f..$to) { if($hd{$l}){print "H$l $hd{$l}\n"; next}
  my @m=grep{ /^(?:དང་པོ|གཉིས་པ|གསུམ་པ|བཞི་པ|ལྔ་པ|དྲུག་པ|བདུན་པ)|ལ་(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད)(?:་|$)/ && !/ཡན་ལག་ལ་བཞི/ } @{$s{$l}||[]}; print " $l ",join(' | ',map{length>55?substr($_,0,55):$_}@m),"\n" if @m } }
