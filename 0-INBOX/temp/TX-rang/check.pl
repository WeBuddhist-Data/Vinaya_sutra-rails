use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $k=shift; sub lines { open my $h,'<:utf8',shift or die "cannot open\n"; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines('source-snapshot.md'); my @want; for (lines("$k-packet.txt")) { push @want,$1 if /^UNPLACED (S\d+) / }
my %a; for (lines('align.tsv')) { my ($s,$l,$o,$p,$e,$sc,$how)=split /\t/; $a{substr($s,1)+0}=[$l,$o] if $how ne 'U' }
my ($err,$r)=(0,0); my %c; my @got;
for (lines("out-$k.tsv")) { next unless /\S/; my ($s,$t,$ln,$anc,$conf)=split /\t/; $r++; push @got,$s; my $bad=sub { print "$s: $_[0]\n"; $err++ };
  $bad->("type") unless $t=~/^[PNA]$/; $bad->("confidence") unless ($conf//'')=~/^[HML]$/; $c{$t}++;
  next unless $t eq 'A'; my ($l)=$ln=~/^L(\d+)$/; unless ($l) { $bad->("line"); next }
  my $o=index($L[$l-1],$anc); $bad->("anchor not in line") if $o<0; next if $o<0; $bad->("anchor not unique") if index($L[$l-1],$anc,$o+1)>=0;
  $bad->("not after a shad") unless $o==0 || substr($L[$l-1],0,$o)=~/[\x{f0d}-\x{f14}][ \x{a0}]*$/;
  my $n=substr($s,1)+0; my $i=$n-1; $i-- while $i>0 && !$a{$i}; my $j=$n+1; $j++ while $j<=7030 && !$a{$j};
  $bad->("before PREV") if $a{$i} && ($l<$a{$i}[0] || ($l==$a{$i}[0] && $o<$a{$i}[1]));
  $bad->("after NEXT") if $a{$j} && ($l>$a{$j}[0] || ($l==$a{$j}[0] && $o>$a{$j}[1])) }
print "missing or out of order\n" and $err++ unless "@got" eq "@want";
print "rows $r of ",scalar(@want),", errors $err, ",join(' ',map {"$_=$c{$_}"} sort keys %c),"\n";
