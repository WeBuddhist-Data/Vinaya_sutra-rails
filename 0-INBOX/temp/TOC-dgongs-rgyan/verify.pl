use strict; use warnings; use utf8; binmode STDOUT,':utf8';
open my $h,'<:utf8','source-snapshot.md' or die; local $/; my $s=<$h>; $/="\n";
sub n { my $x=shift; $x=~s/\x{0F0C}/་/g; $x=~s/\x{A0}/ /g; $x=~s/\s+/ /g; $x } $s=n($s);
my @ord=qw(དང་པོ གཉིས་པ གསུམ་པ བཞི་པ ལྔ་པ དྲུག་པ བདུན་པ བརྒྱད་པ དགུ་པ བཅུ་པ བཅུ་གཅིག་པ བཅུ་གཉིས་པ བཅུ་གསུམ་པ);
open $h,'<:utf8','assembled2.tsv' or die; my ($nv,$bad,$ob,$shad)=(0,0,0,0); my %empty;
while (<$h>) { chomp; my($id,$t,$ln,$au,$k,$e,$c,$bare)=split /\t/;
  if ($t!~/(།|[གཀཤ][ིེོུ]?|༽|\])$/) { print "SHAD $id L$ln $t\n" } if ($t=~/ང།$/) { print "NGA $id L$ln $t\n" }
  my $body=n($t); $body=~s/།$//;
  if ($au ne 'C' && $au ne 'X') { my ($o)=grep { index($body,$_)==0 } sort { length($b)<=>length($a) } @ord;
    if (defined $o) { my ($i)=grep { $ord[$_] eq $o } 0..$#ord; print "ORD $id L$ln k=$k $t\n" if $k ne '-' && $k!=$i+1; $body=substr($body,length $o); $body=~s/^[་ ]+//; $body=~s/^།\s*// } else { print "NOORD $id L$ln $t\n" } }
  next unless length $body; $body=~s/་$//;
  if (index($s,$body)<0) { print "NOTVERB $id L$ln $t\n"; $nv++ } }
