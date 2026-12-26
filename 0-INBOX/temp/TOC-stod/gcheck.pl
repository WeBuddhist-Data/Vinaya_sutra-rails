use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md'; my @L=<$h>; my @body=grep{ $L[$_]!~/^#/ && $L[$_]=~/\S/ } 0..$#L;
my %hd; open $h,'<:utf8','heads.txt'; while(<$h>){ chomp; /^L(\d+) (\S+) (.*)$/ or next; $hd{$1}=$3 }
my @g=grep{$hd{$_}=~/གཞུང་དོན།?$/ && $hd{$_}!~/དངོས|གསུམ་པ་གཞུང/} sort{$a<=>$b} keys %hd; my %used;
for my $bi (0..$#body) { my $l=$body[$bi]+1; my $prev=$bi?$body[$bi-1]+1:0; my $t=$L[$l-1]; $t=~tr/\x{f0c}/\x{f0b}/;
  for my $s (split /[།༎]+/,$t) { $s=~s/^[\s་༄༅༈]+|[\s་]+$//g; next unless $s=~/^(?:(?:དང་པོ|གཉིས་པ|གསུམ་པ)་)?གཞུང་དོན་(?:ནི|ལ་(?:གཉིས|གསུམ)(?:་ལས)?)$/ || $s=~/^(?:དང་པོ|གཉིས་པ)་གཞུང་དོན/;
    my ($hit)=grep{!$used{$_} && $_>$prev-14 && $_<$l} reverse @g; if($hit){$used{$hit}=1} else { print "L$l no-heading: $s\n" } } }
print "gzhung-don headings ",scalar(@g),", unused ",join(' ',map{"L$_"} grep{!$used{$_}} @g),"\n";
