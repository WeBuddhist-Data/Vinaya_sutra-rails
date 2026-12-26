use strict; use warnings; use utf8; binmode STDOUT,':utf8';
do './common.pl' if 0;
my @W=qw(x དང་པོ གཉིས་པ གསུམ་པ བཞི་པ ལྔ་པ དྲུག་པ བདུན་པ བརྒྱད་པ དགུ་པ བཅུ་པ བཅུ་གཅིག་པ བཅུ་གཉིས་པ བཅུ་གསུམ་པ བཅུ་བཞི་པ བཅོ་ལྔ་པ བཅུ་དྲུག་པ བཅུ་བདུན་པ བཅོ་བརྒྱད་པ བཅུ་དགུ་པ ཉི་ཤུ་པ);
my %ORD=map{$W[$_]=>$_}1..$#W; my $ORDRE=join '|',sort{length($b)<=>length($a)} @W[1..$#W];
my $NUMRE='གཉིས|གསུམ|བཞི|ལྔ|དྲུག|བདུན|བརྒྱད|དགུ|བཅུ';
open my $h,'<:utf8','source-snapshot.md'; my @L=<$h>; my @body=grep{ $L[$_]!~/^#/ && $L[$_]=~/\S/ } 0..$#L;
my %hd; open $h,'<:utf8','heads.txt'; while(<$h>){ chomp; /^L(\d+) (\S+) (.*)$/ or next; my ($l,$id,$t)=($1,$2,$3); my $o=0; $o=$ORD{$1} if $t=~s/^($ORDRE)(?=་|$)་?//; (my $p=$id)=~s/-0$//; my @a=split /-/,$p; $hd{$l}={id=>$p,t=>$t,o=>$a[-1],used=>0} }
my @hl=sort{$a<=>$b} keys %hd;
my (@miss,$tot);
for my $bi (0..$#body) { my $l=$body[$bi]+1; my $from=$bi>=1?$body[$bi-1]+1:0; my $to=$bi<$#body?$body[$bi+1]+1:@L;
  my $txt=$L[$l-1]; $txt=~s/\s*\^[\w-]+\s*$//; $txt=~tr/\x{f0c}\x{a0}/\x{f0b} /;
  for my $s (split /[།༎༈༄༅]+/,$txt) { $s=~s/^[\s་]+|[\s་]+$//g;
    next unless $s=~/^($ORDRE)(?=་|$)(.*)$/; my ($o,$rest)=($ORD{$1},$2);
    next unless $rest=~/་ནི$/ || $rest=~/་ལ་(?:$NUMRE)(?:་(?:སྟེ|ཏེ|ལས))?$/ || $rest eq '';
    $tot++;
    my ($hit)=grep { !$hd{$_}{used} && $hd{$_}{o}==$o && $_>$from-1 && $_<$l } reverse @hl;
    ($hit)=grep { !$hd{$_}{used} && $hd{$_}{o}==$o && $_>$from-12 && $_<$to } @hl unless $hit;
    if ($hit) { $hd{$hit}{used}=1 } else { push @miss,"L$l\t$s\t(near: ".join(', ',map{"$hd{$_}{o}:$hd{$_}{t}"} grep{$_>$from-8 && $_<$to} @hl).")" } } }
print "take-ups $tot, without heading ",scalar(@miss),"\n"; print "$_\n" for @miss;
