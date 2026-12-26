use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my @W=qw(དང་པོ གཉིས་པ གསུམ་པ བཞི་པ ལྔ་པ དྲུག་པ བདུན་པ བརྒྱད་པ དགུ་པ བཅུ་པ བཅུ་གཅིག་པ བཅུ་གཉིས་པ བཅུ་གསུམ་པ བཅུ་བཞི་པ བཅོ་ལྔ་པ བཅུ་དྲུག་པ བཅུ་བདུན་པ བཅོ་བརྒྱད་པ བཅུ་དགུ་པ ཉི་ཤུ་པ); my $O=join '|',sort{length($b)<=>length($a)} @W;
sub norm { my $x=shift; $x=~tr/\x{f0c}\x{a0}/\x{f0b} /; $x=~s/[།༎༈༄༅\s]//g; $x=~s/་+$//; $x }
open my $h,'<:utf8','source-snapshot.md'; my @L=<$h>; my @b=map{ /^#/?'':norm($_)."་" } @L; my $all=join '',@b;
open $h,'<:utf8','heads.txt'; my ($near,$far,$no)=(0,0,0); open my $w,'>:utf8','n-miss.txt';
while(<$h>){ chomp; /^L(\d+) (\S+) (.*)$/ or next; my ($l,$id,$t)=($1,$2,$3); next if $id=~/^(I|0)/; $t=~s/^($O)(?=་|$)་?//; my $n=norm($t);
  my $win=join '',@b[($l>60?$l-60:0)..($l+30<$#b?$l+30:$#b)];
  if (index($win,$n)>=0) { $near++ } elsif (index($all,$n)>=0) { $far++; print $w "FAR\t$l\t$id\t$t\n" } else { $no++; print $w "NONE\t$l\t$id\t$t\n" } }
print "exact nearby $near, elsewhere $far, not verbatim $no\n";
