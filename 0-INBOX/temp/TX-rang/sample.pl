use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub lines { open my $h,'<:utf8',shift or die; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my $d='0-INBOX/temp/TX-rang'; my @L=lines("$d/source-snapshot.md"); my %u; for (lines("$d/units.tsv")) { my @f=split /\t/,$_,4; $u{substr($f[0],1)+0}=$f[3] }
my @g=lines("$d/groups.tsv"); my $step=int(@g/$ARGV[1]);
for (my $i=$ARGV[0];$i<@g;$i+=$step) { my ($a,$b,$l,$o)=split /\t/,$g[$i]; my ($x,$y)=map { substr($_,1)+0 } $a,$b; my ($l2,$o2)=(split /\t/,$g[$i+1]//'')[2,3];
  my $end=defined $l2 && $l2==$l ? $o2-$o : 260; $end=260 if $end>260;
  print "== $a..$b L$l\@$o\n ROOT: ",join(' / ',map { my $t=$u{$_}; $t=~s/\\n/ /g; $t } $x..($y>$x+3?$x+3:$y)),"\n COMM: ",substr($L[$l-1],$o,$end),"\n" }
