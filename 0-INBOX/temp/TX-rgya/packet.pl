use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub lines { open my $h,'<:utf8',shift or die; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines('source-snapshot.md'); my @U=map { [split /\t/] } lines('units.tsv');
our %R; do './ranges.pl' or die;
my %mark; for (lines('match.tsv')) { my($s,$n,$l)=split /\t/; next if $n<5; my @l=split /,/,$l; next if @l>4; push @{$mark{$_}},$s for @l }
for my $k (sort keys %R) { my($la,$lb,$x,$y)=@{$R{$k}}; $lb||=@L;
  open my $c,'>:utf8',"$k-comm.txt"; for my $n ($la..$lb) { my $t=$L[$n-1]; next unless $t=~/\S/;
    my @m; for my $key (grep { /^$n:/ } keys %mark) { my ($off)=$key=~/:(\d+)/; for my $s (@{$mark{$key}}) { my $v=substr($s,1)+0; push @m,[$off,$s] if $v>=$x && $v<=$y } }
    for (sort { $b->[0]<=>$a->[0] } @m) { substr($t,$_->[0],0)="\x{27e6}$_->[1]\x{27e7}" }
    print $c "L$n\t$t\n" }
  close $c; open my $r,'>:utf8',"$k-root.txt"; my $last=''; for (@U[$x-1..$y-1]) { print $r "## $_->[1]\n" if $_->[1] ne $last; $last=$_->[1]; my $t=$_->[3]; $t=~s/\\n/ /g; print $r "$_->[0]\t$t\n" } close $r;
  printf "%s lines %d-%d sutras S%04d-S%04d comm %dK root %dK\n",$k,$la,$lb,$x,$y,map { (-s "$k-$_.txt")/1024 } qw(comm root) }
