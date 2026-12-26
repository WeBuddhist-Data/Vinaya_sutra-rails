use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','seg.tsv'; my @s=map{chomp;[split /\t/,$_,2]}<$h>;
my %w=map{$_=>1} @ARGV; my $skip=-1;
for my $i (0..$#s) { my ($l,$t)=@{$s[$i]}; next unless $w{$l}; next if $t=~/ཡན་ལག་ལ་བཞི/;
  next unless $t=~/ལ་(?:གཉིས|གསུམ)(?:་ལས|་སྟེ)?/ || $t=~/སྤྱི་དོན/;
  my @n=map{ substr($s[$_][1],0,34) } grep{$_<=$#s} $i+1..$i+3;
  print "$l [",substr($t,-70),"] ",join(' / ',@n),"\n" }
