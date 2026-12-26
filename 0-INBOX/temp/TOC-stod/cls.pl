use strict; use warnings; use utf8; binmode STDOUT,':utf8';
our $ORD=qr/(?:དང་པོ|གཉིས་པ|གསུམ་པ|བཞི་པ|ལྔ་པ|དྲུག་པ|བདུན་པ|བརྒྱད་པ|དགུ་པ|བཅུ་པ|བཅུ་[^་]+་?པ)/;
our $NUM=qr/(?:གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ(?:་[^་]+)?|ཉི་ཤུ(?:་[^་]+)*)/;
open my $h,'<:utf8','seg.tsv'; my @s=map{chomp; [split /\t/,$_,2]}<$h>;
my %c;
for my $i (0..$#s) { my ($l,$t)=@{$s[$i]};
  my $d = $t=~/(?:^|་)ལ་$NUM(?:་(?:སྟེ|ཏེ|ལས|དེ|ཡོད་དེ))?$/;
  my $T = $t=~/^$ORD(?=་|$)/ && ($d || $t=~/་ནི$/ || $t=~/^$ORD$/);
  next unless $d||$T; my $k=($T?'T':'').($d?'D':''); $c{$k}++; print "$i\t$l\t$k\t$t\n" }
print STDERR join(' ',map{"$_=$c{$_}"} sort keys %c),"\n";
