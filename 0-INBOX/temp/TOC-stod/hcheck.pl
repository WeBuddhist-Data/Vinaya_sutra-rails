use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my @W=qw(x དང་པོ གཉིས་པ གསུམ་པ བཞི་པ ལྔ་པ དྲུག་པ བདུན་པ བརྒྱད་པ དགུ་པ བཅུ་པ བཅུ་གཅིག་པ བཅུ་གཉིས་པ བཅུ་གསུམ་པ བཅུ་བཞི་པ བཅོ་ལྔ་པ བཅུ་དྲུག་པ བཅུ་བདུན་པ བཅོ་བརྒྱད་པ བཅུ་དགུ་པ ཉི་ཤུ་པ);
my %ORD=map{$W[$_]=>$_}1..$#W; my $ORDRE=join '|',sort{length($b)<=>length($a)} keys %ORD;
open my $h,'<:utf8','heads.txt'; my (%seen,@ids,%node);
while(<$h>){ chomp; /^L(\d+) (\S+) (.*)$/ or next; my ($l,$id,$t)=($1,$2,$3); (my $p=$id)=~s/-0$//; next if $p=~/^I/;
  my $ord; $ord=$ORD{$1} if $t=~s/^($ORDRE)(?=་|$)་?//;
  print "DUP $p L$l (also L$node{$p}{l})\n" if $node{$p}; $node{$p}={l=>$l,t=>$t,ord=>$ord}; push @ids,$p }
my (%kids,$bad);
for my $p (@ids) { my @a=split /-/,$p; my $last=pop @a; my $par=join '-',@a;
  print "ORPHAN $p L$node{$p}{l}\n" if $par ne '' && !$node{$par};
  my $prev=$kids{$par}//0; print "GAP L$node{$p}{l} $p after child $prev $node{$p}{t}\n" if $last!=$prev+1; $kids{$par}=$last;
  print "ORD L$node{$p}{l} id-last=$last ordinal=$node{$p}{ord} $node{$p}{t}\n" if $node{$p}{ord} && $node{$p}{ord}!=$last }
my %d; $d{scalar(split /-/,$_)}++ for @ids; print "nodes ",scalar(@ids),"; depth ",join(' ',map{"$_:$d{$_}"} sort{$a<=>$b} keys %d),"\n";
print "single-child parents: ",scalar(grep{$_ ne '' && $kids{$_}==1} keys %kids),"\n";
