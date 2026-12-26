use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-dgongs';
sub lines { open my $h,'<:utf8',shift or die; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines("$d/source-snapshot.md");
my @U=map { [split /\t/] } lines("$d/units.tsv");
my @T=map { [split /\t/] } lines('0-INBOX/temp/TOC-dgongs-rgyan/assembled2.tsv');
my %chunk=(A=>[28,1240,1,51],B=>[1241,2063,52,809],C=>[2064,2833,810,1577],D=>[2834,3447,1578,3949],
 E=>[3448,3936,3950,0],F=>[3937,4544,0,5269],G=>[4545,4932,5270,5912],H=>[4933,scalar(@L),5913,scalar(@U)]);
my ($g2)=grep { $_->[1] eq '2-1' } @U; my $s2=substr($g2->[0],1)+0; $chunk{E}[3]=$s2-1; $chunk{F}[2]=$s2;
my %mark; for (lines("$d/match.tsv")) { my($s,$n,$l)=split /\t/; next if $n<5; my @l=split /,/,$l; next if @l>4; push @{$mark{$_}},$s for @l }
for my $k (sort keys %chunk) { my($la,$lb,$x,$y)=@{$chunk{$k}};
  open my $c,'>:utf8',"$d/$k-comm.txt"; for my $n ($la..$lb) { my $t=$L[$n-1]; next unless $t=~/\S/;
    my @m; for my $off (grep { defined } map { /^$n:(\d+)$/ ? $1 : undef } keys %mark) { for my $s (@{$mark{"$n:$off"}}) { my $v=substr($s,1)+0; push @m,[$off,$s] if $v>=$x && $v<=$y } }
    for (sort { $b->[0]<=>$a->[0] } @m) { substr($t,$_->[0],0)="\x{27e6}$_->[1]\x{27e7}" }
    print $c "L$n\t$t\n" }
  open my $r,'>:utf8',"$d/$k-root.txt"; my $last=''; for (@U[$x-1..$y-1]) { print $r "## $_->[1]\n" if $_->[1] ne $last; $last=$_->[1]; my $t=$_->[3]; $t=~s/\\n/ /g; print $r "$_->[0]\t$t\n" }
  open my $o,'>:utf8',"$d/$k-toc.txt"; for (@T) { print $o "L$_->[2]\t$_->[0] $_->[1]\n" if $_->[2]>=$la && $_->[2]<=$lb }
  printf "%s lines %d-%d sutras S%04d-S%04d files %dK %dK %dK\n",$k,$la,$lb,$x,$y,map { (-s "$d/$k-$_.txt")/1024 } qw(comm root toc) }
