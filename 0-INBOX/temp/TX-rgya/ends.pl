use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md'; my @L=<$h>; s/\s+\z// for @L;
my %c; my @odd; open $h,'<:utf8','placed.tsv'; my %seen;
while(<$h>){ my @f=split /\t/; my($n)=$f[2]=~/(\d+)/; my $o=$f[3]; next if $seen{"$n:$o"}++;
  my $pre; if ($o>0) { $pre=substr($L[$n-1],0,$o) } else { my $m=$n-1; $m-- while $m>0 && ($L[$m-1]!~/\S/ || $L[$m-1]=~/^#/); $pre=$m>0?$L[$m-1]:''; }
  $pre=~s/\s*\^[\w-]+\s*$//; $pre=~s/[\s\x{a0}\x{f0d}-\x{f14}]+$//; my ($last)=$pre=~/([^\x{f0b}\s\x{f0d}]+)\x{f0b}?$/; $last//='';
  $c{$last=~/(?:\x{f7c}|\x{f7a}|\x{f72}|\x{f74})?$/ ? $last : $last}++;
  push @odd,[$f[1],$n,$o,substr($pre,-70)] if $last=~/^(?:ཏེ|སྟེ|དེ|ལ|ལས|ནས|དང|ན|ཞིང|ཅིང|ཤིང|འི|ཀྱི|གྱི|གི|ཡི|ཀྱིས|གྱིས|གིས|སུ|རུ|དུ|ཏུ|པས|བས|པའི|བའི|མའི|ཡང|ཀྱང|ནི|གྱིན)$/ || $last=~/(?:འི|འམ)$/ }
print "suspicious ",scalar(@odd),"\n"; print "$_->[0] L$_->[1] \@$_->[2] ...$_->[3]\n" for @odd;
