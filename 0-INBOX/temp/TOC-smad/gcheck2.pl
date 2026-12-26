use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md'; my @L=<$h>; my @body=grep{ $L[$_]!~/^#/ && $L[$_]=~/\S/ } 0..$#L;
my %hd; open $h,'<:utf8','heads.txt'; while(<$h>){ chomp; /^L(\d+) (\S+) (.*)$/ or next; $hd{$1}=$3 }
for my $name (qw(གཞུང་དོན གཞུང་གི་དོན མདོར་བསྟན རྒྱས་བཤད དངོས ཞར་བྱུང་ ཞར་བྱུང དགོས་པ སྤྱི་དོན བསླབ་བྱ རྣམ་གཞག ལྟུང་མེད སེལ་བ ཡན་ལག་གི་མཚན་ཉིད ལྟུང་བ་རྣམ་གཞག)) {
 my @g=grep{$hd{$_}=~/(?:^|་)$name/} sort{$a<=>$b} keys %hd; my %used; my @miss; my $tot=0;
 for my $bi (0..$#body) { my $l=$body[$bi]+1; my $prev=$bi?$body[$bi-1]+1:0; my $t=$L[$l-1]; $t=~tr/\x{f0c}/\x{f0b}/;
  for my $s (split /[།༎]+/,$t) { $s=~s/^[\s་༄༅༈]+|[\s་]+$//g; next unless $s=~/^(?:(?:དང་པོ|གཉིས་པ|གསུམ་པ|བཞི་པ)་)?$name་(?:ནི|ལ|ལ་(?:གཉིས|གསུམ|བཞི)(?:་ལས)?)$/; $tot++;
    my ($hit)=grep{!$used{$_} && $_>$prev-14 && $_<$l} reverse @g; if($hit){$used{$hit}=1} else { push @miss,"L$l" } } }
 print "$name: take-ups $tot, without heading ",scalar(@miss),": @miss\n" }
