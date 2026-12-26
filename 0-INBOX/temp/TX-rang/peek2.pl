use strict; use warnings; use utf8; binmode STDOUT,':utf8';
# usage: perl peek2.pl S0001 S0020   -> sutra text, placement and the commentary text around the quote
open my $h,'<:utf8','source-snapshot.md' or die; my @L=<$h>; s/[\r\n]+$// for @L;
my %u; open $h,'<:utf8','units.tsv' or die; while(<$h>){ chomp; my @f=split /\t/,$_,4; $u{$f[0]}=$f[3] }
my ($a,$b)=map { /(\d+)/ } @ARGV; open $h,'<:utf8','align.tsv' or die;
while(<$h>){ chomp; my ($s,$l,$o,$p,$e,$sc,$how)=split /\t/; my $k=substr($s,1)+0; next if $k<$a || $k>$b;
  if (($how//'') eq 'U' || $l eq '') { print "$s UNPLACED  [$u{$s}]\n"; next }
  my $from=$o>60?$o-60:0; print "$s L$l:$o $sc $how [$u{$s}]\n     …",substr($L[$l-1],$from,$o-$from),"⟦",substr($L[$l-1],$o,90),"\n" }
