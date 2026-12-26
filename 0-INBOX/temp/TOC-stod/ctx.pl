use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md'; my @L=<$h>;
for my $a (@ARGV) { my ($l,$pat)=split /:/,$a; print "=== L$l\n";
  for my $i ($l-10..$l+1) { my $t=$L[$i-1]; chomp $t; next unless $t=~/\S/;
    if ($t=~/^#+\s*(.*?)\s*\^([\d-]+)/) { my ($x,$id)=($1,$2); $x=~s/\*//g; print "  H$i $id $x\n" } elsif ($i==$l) { my $p=index($t,$pat||''); $p=0 if $p<0; print "  B$i …",substr($t,$p>60?$p-60:0,260),"…\n" } } }
