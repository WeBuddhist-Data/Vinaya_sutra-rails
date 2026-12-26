use strict; use warnings; use utf8; binmode STDOUT,':utf8';
# share of each row's root syllable bigrams found between its insertion point and the next row's
my ($d,$parts)=@ARGV;
sub lines { open my $h,'<:utf8',shift or die; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines("$d/source-snapshot.md"); my %U=map { my @f=split /\t/; ($f[0],$f[3]) } lines("$d/units.tsv");
my @off; my $all=''; for (@L) { push @off,length $all; $all.=(/^#/?'':$_)."\n" }
my @R; for my $k (split //,$parts) { for (lines("$d/out-$k.tsv")) { next unless /\S/; my($a,$b,$l,$anc)=split /\t/; $l=~s/^L//; push @R,[$k,$a,$b,$l,$off[$l-1]+index($L[$l-1],$anc)] } }
my (%sum,%n,%low,@low);
for my $i (0..$#R) { my($k,$a,$b,$l,$p)=@{$R[$i]}; my $j=$i+1; $j++ while $j<@R && $R[$j][4]==$p; my $q=$j<@R?$R[$j][4]:length $all;
  my $block=substr($all,$p,$q-$p+200); my %bg; my @s=$block=~/([\x{f40}-\x{fbc}]+)/g; $bg{"$s[$_] $s[$_+1]"}=1 for 0..$#s-1;
  my ($hit,$tot)=(0,0); for my $v (substr($a,1)..substr($b,1)) { my @r=$U{sprintf('S%04d',$v)}=~/([\x{f40}-\x{fbc}]+)/g; for (0..$#r-1) { $tot++; $hit++ if $bg{"$r[$_] $r[$_+1]"} } }
  next unless $tot>=4; my $f=$hit/$tot; $sum{$k}+=$f; $n{$k}++; if ($f<0.35) { $low{$k}++; push @low,"$k $a-$b L$l ".sprintf('%.2f',$f) } }
for (sort keys %n) { printf "%s rows %d mean %.2f low(<.35) %d (%.0f%%)\n",$_,$n{$_},$sum{$_}/$n{$_},$low{$_}//0,100*($low{$_}//0)/$n{$_} }
if ($ENV{SHOW}) { print "$_\n" for grep { /^$ENV{SHOW} / } @low }
