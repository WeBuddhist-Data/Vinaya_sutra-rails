use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TOC-dgongs-rgyan';
open my $h,'<:utf8',"$d/source-snapshot.md" or die; my @l=<$h>; s/[\r\n]+$// for @l;
my $tot=0; $tot+=length for grep {/\S/} @l; my $per=$tot/8;
my ($c,$sz,@start)=(1,0,1);
for my $j (0..$#l) { $sz+=length $l[$j] if $l[$j]=~/\S/; if ($sz>=$per*$c && $c<8) { push @start,$j+2; $c++ } }
open $h,'<:utf8',"$d/clauses.tsv" or die; my @cl=<$h>;
for my $k (0..7) { my $n=$k+1; my $a=$start[$k]; my $b=$k<7 ? $start[$k+1]-1 : scalar @l; my $s=0;
  open my $o,'>:utf8',"$d/read/c$n.txt" or die;
  for my $j ($a..$b) { my $x=$l[$j-1]; $x=~s/\x{200b}//g; $x=~s/\x{a0}/ /g; next unless $x=~/\S/; $s+=length $x;
    my @seg; while (length $x>700) { my $p=rindex(substr($x,0,700),'།'); $p=699 if $p<300; push @seg,substr($x,0,$p+1); $x=substr($x,$p+1) } push @seg,$x;
    print $o "$j| ",shift(@seg),"\n"; print $o "$j+ $_\n" for @seg }
  open my $p,'>:utf8',"$d/read/earlier-c$n.tsv" or die;
  for (@cl) { my ($ln)=/^(\d+)\./; print $p $_ if $ln<$a && /^\S+\tAE?\t/ }
  print "c$n lines $a-$b chars $s\n" }
