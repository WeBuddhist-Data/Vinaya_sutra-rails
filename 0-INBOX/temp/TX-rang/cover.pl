use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub lines { open my $h,'<:utf8',shift or die; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines('source-snapshot.md'); my %u; my %bl; for (lines('units.tsv')) { my @f=split /\t/,$_,4; $u{substr($f[0],1)+0}=$f[3]; $bl{substr($f[0],1)+0}=$f[1] }
sub sy { my $t=shift; $t=~s/\\n/ /g; $t=~/([\x{f40}-\x{fbc}\x{f00}]+)/g }
my @g=map { [split /\t/] } lines('groups.tsv');
my %h; my ($n,%ch)=(0); 
for my $i (0..$#g) { my ($a,$b,$l,$o)=@{$g[$i]}; my $next=$g[$i+1]; my $seg;
  my ($l2,$o2)=$next?($next->[2],$next->[3]):($l,length $L[$l-1]);
  if ($l2==$l) { $seg=substr($L[$l-1],$o,$o2-$o) } else { $seg=join(' ',substr($L[$l-1],$o),@L[$l..$l2-2],substr($L[$l2-1],0,$o2)) }
  $seg=substr($seg,0,4000); my %S=map {$_=>1} sy($seg);
  for my $s (substr($a,1)+0..substr($b,1)+0) { my @w=sy($u{$s}); next unless @w; my $k=grep {$S{$_}} @w; my $c=$k/@w; $n++;
    $h{$c>=0.8?'80-100%':$c>=0.5?'50-79%':'<50%'}++; my ($chp)=$bl{$s}=~/^([^-]+)/; $ch{$chp}[0]=$l if !defined $ch{$chp}[0] || $l<$ch{$chp}[0]; $ch{$chp}[1]=$l if !defined $ch{$chp}[1] || $l>$ch{$chp}[1] } }
print "sutras $n: ",join(', ',map {"$_ of words present below = $h{$_}"} sort keys %h),"\n";
print "root chapter $_: commentary L$ch{$_}[0]-L$ch{$_}[1]\n" for sort { ($a=~/^\d/?$a:99) <=> ($b=~/^\d/?$b:99) } keys %ch;
# sutras mostly absent below their place
my (@low); for my $i (0..$#g) { my ($a,$b,$l,$o)=@{$g[$i]}; my $next=$g[$i+1]; my ($l2,$o2)=$next?($next->[2],$next->[3]):($l,length $L[$l-1]);
  my $seg= $l2==$l ? substr($L[$l-1],$o,$o2-$o) : join(' ',substr($L[$l-1],$o),@L[$l..$l2-2],substr($L[$l2-1],0,$o2)); my %S=map {$_=>1} sy(substr($seg,0,4000));
  for my $s (substr($a,1)+0..substr($b,1)+0) { my @w=sy($u{$s}); next unless @w>=6; my $k=grep {$S{$_}} @w; push @low,[$s,$l,$o,$k/@w,$u{$s},substr($seg,0,150)] if $k/@w<0.4 } }
print scalar(@low)," long sutras under 40%\n"; for (@low) { printf "S%04d L%d\@%d %.2f [%s]\n    %s\n",@{$_}[0..3],substr($_->[4],0,90),$_->[5] }
