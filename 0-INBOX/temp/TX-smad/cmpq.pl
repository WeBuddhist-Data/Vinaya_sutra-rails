use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub lines { open my $h,'<:utf8',shift or die; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines('source-snapshot.md'); my %U=map { my @f=split /\t/; ($f[0],\@f) } lines('units.tsv');
my (%pl,%at,@order); for my $k ('A'..'E') { for (lines("out-$k.tsv")) { next unless /\S/; my($a,$b,$l,$anc,$c)=split /\t/; $l=~s/^L//; my $o=index($L[$l-1],$anc); push @order,[$a,$b,$l,$o,$c]; for my $v (substr($a,1)..substr($b,1)) { $at{sprintf('S%04d',$v)}=$#order } } }
my @nonblank=grep { $L[$_-1]=~/\S/ && $L[$_-1]!~/^#/ } 1..@L; my %rank; $rank{$nonblank[$_]}=$_ for 0..$#nonblank;
my ($n,$far)=(0,0);
for (lines('chain.txt')) { /^(S\d+)\t\S+\tL(\d+)\t/ or next; my($s,$q)=($1,$2); my $r=$at{$s}; next unless defined $r; $n++;
  my $here=$order[$r]; my $next=$order[$r+1]; my $from=$here->[2]; my $to=$next?$next->[2]:@L;
  # quote should fall between this row's insertion line and the next row's
  my $d=0; if ($q<$from) { $d=($rank{$from}//0)-($rank{$q}//0) } elsif ($q>$to) { $d=($rank{$q}//0)-($rank{$to}//0) }
  next if $d<=1; $far++; print "$s row $here->[0]-$here->[1] L$from (next L$to) quoted L$q d=$d\n" }
print "chain quotes checked $n, outside the row's span by >1 paragraph: $far\n";
my @sz=sort { $b->[0]<=>$a->[0] } map { [substr($_->[1],1)-substr($_->[0],1)+1,$_] } @order; print "rows ",scalar(@order),"; biggest: ",join(', ',map { "$_->[0]\@L$_->[1][2]" } @sz[0..11]),"\n";
