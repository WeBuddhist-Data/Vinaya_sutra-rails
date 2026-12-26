use strict; use warnings; use utf8; binmode STDOUT,':utf8';
# usage: perl check.pl X     (run inside this folder)
our %R; do './ranges.pl' or die;
my $k=shift; my ($la,$lb,$x,$y)=@{$R{$k}};
sub lines { open my $h,'<:utf8',shift or die "cannot open\n"; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines('source-snapshot.md'); $lb||=@L; my ($next,$pl,$po,$err,$n)=($x,0,0,0,0); my %c;
for (lines("out-$k.tsv")) { next unless /\S/; my ($a,$b,$ln,$anc,$conf)=split /\t/; $n++;
  my $bad=sub { print "row $n ($a-$b $ln): $_[0]\n"; $err++ };
  my ($i)=($a//'')=~/^S(\d+)$/; my ($j)=($b//'')=~/^S(\d+)$/; my ($l)=($ln//'')=~/^L(\d+)$/;
  unless (defined $i && defined $j && $l && defined $anc) { $bad->("bad row"); next }
  $bad->("expected to start at S".sprintf('%04d',$next)) unless $i==$next; $bad->("last before first") if $j<$i; $next=$j+1;
  $bad->("line outside your part") if $l<$la || $l>$lb;
  my $t=$L[$l-1]; $bad->("heading line") if $t=~/^#/; my $o=index($t,$anc); if ($o<0) { $bad->("anchor not in line"); next }
  $bad->("anchor occurs twice in the line; make it longer") if index($t,$anc,$o+1)>=0;
  $bad->("no shad before the insertion point") if $o>0 && substr($t,0,$o)!~/(?:[\x{f08}\x{f0d}-\x{f14}]|[\x{f40}\x{f42}\x{f64}][\x{f71}-\x{f84}]*[ \x{a0}])[\s\x{a0}]*$/;
  $bad->("previous line does not end with a shad") if $o==0 && $l>1 && $L[$l-2]=~/\S/ && $L[$l-2]!~/^#/ && $L[$l-2]!~/(?:[\x{f08}\x{f0d}-\x{f14}]|[\x{f40}\x{f42}\x{f64}][\x{f71}-\x{f84}]*)[\s\x{a0}]*(?:\^[\w-]+)?[\s\x{a0}]*$/;
  $bad->("goes backwards in the commentary") if $l<$pl || ($l==$pl && $o<$po); ($pl,$po)=($l,$o); $c{$conf//'?'}++ }
if ($next!=$y+1) { print "coverage ends at S",sprintf('%04d',$next-1),", should end at S",sprintf('%04d',$y),"\n"; $err++ }
print "rows $n, errors $err, ",join(' ',map {"$_=$c{$_}"} sort keys %c),"\n";
