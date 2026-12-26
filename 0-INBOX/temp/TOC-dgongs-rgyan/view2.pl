use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my($a,$b)=@ARGV; my $prev='';
for my $c (1..8) { open my $h,'<:utf8',"parts/c$c.tsv" or die; while(<$h>){ s/[\r\n]+$//; next unless /\S/; my($ln,$cue,$k,$t,$e,$au,$cnt)=split /\t/; next if $ln<$a||$ln>$b||$t=~/མི་འདུག/;
  $t=~s/^(?:དང་པོ|\S+?་པ)་//; $t=~s/་(?:བཤད་པ|དངོས་བཤད་པ)།$//; $t=substr($t,0,26);
  print $ln eq $prev ? ' ' : "\n$ln:", "$k/$cnt", ($e eq $ln?'':"<$e"), " $t"; $prev=$ln } }
print "\n";
