use strict; use warnings; use utf8; binmode STDOUT,':utf8';
# usage (inside this folder): perl check.pl K
my $k=shift; sub lines { open my $h,'<:utf8',shift or die "cannot open\n"; my @l=<$h>; s/[\r\n]+$// for @l; @l }
sub n { my $s=shift; $s=~tr/\x{f0c}\x{a0}/\x{f0b} /; $s }
my @L=lines('source-snapshot.md'); my ($err,$r,$p)=(0,0,0); my %c;
for (lines("c$k.tsv")) { next unless /\S/; $r++; my @f=split /\t/; my ($ln,$type,$lv,$name,$quote)=@f; my $bad=sub { print "row $r: $_[0]\n"; $err++ };
  my ($l)=($ln//'')=~/^L(\d+)$/; unless ($l && defined $quote) { $bad->("bad row"); next }
  $bad->("type") unless $type=~/^(END|START|LIST|ITEM)$/; $bad->("level") unless $lv=~/^[1-9]$/;
  $bad->("quote not in line $l") if index(n($L[$l-1]),n($quote))<0;
  (my $x=n($name))=~s/[་། ]+$//; $bad->("name is not inside the quote: $name") if index(n($quote),$x)<0;
  $bad->("out of order") if $l<$p; $p=$l; $c{$type}++ }
print "rows $r, errors $err, ",join(' ',map {"$_=$c{$_}"} sort keys %c),"\n";
