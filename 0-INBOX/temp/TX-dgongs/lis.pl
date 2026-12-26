use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-dgongs';
my %u; open my $h,'<:utf8',"$d/units.tsv"; while(<$h>){chomp; my @f=split /\t/; $u{$f[0]}=\@f}
my @A; open $h,'<:utf8',"$d/match.tsv"; while(<$h>){chomp; my($s,$n,$l)=split /\t/; next if $n<5; my @l=split /,/,$l; next unless @l==1; my($ln)=split /:/,$l[0]; push @A,[$s,$ln,$n]}
# max-weight increasing chain
my (@w,@p); my $best=0;
for my $i (0..$#A){ $w[$i]=$A[$i][2]; $p[$i]=-1; for my $j (0..$i-1){ if($A[$j][1]<=$A[$i][1] && $w[$j]+$A[$i][2]>$w[$i]){$w[$i]=$w[$j]+$A[$i][2];$p[$i]=$j} } $best=$i if $w[$i]>$w[$best] }
my @c; for(my $i=$best;$i>=0;$i=$p[$i]){ unshift @c,$i }
print "unique ",scalar(@A)," in chain ",scalar(@c),"\n";
for (@c){ my($s,$ln)=@{$A[$_]}; print "$s\t$u{$s}[1]:$u{$s}[2]\tL$ln\t",substr($u{$s}[3],0,50),"\n" }
