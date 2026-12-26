use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my @W=qw(x དང་པོ གཉིས་པ གསུམ་པ བཞི་པ ལྔ་པ དྲུག་པ བདུན་པ བརྒྱད་པ དགུ་པ བཅུ་པ བཅུ་གཅིག་པ བཅུ་གཉིས་པ བཅུ་གསུམ་པ བཅུ་བཞི་པ བཅོ་ལྔ་པ བཅུ་དྲུག་པ བཅུ་བདུན་པ བཅོ་བརྒྱད་པ བཅུ་དགུ་པ ཉི་ཤུ་པ);
my $ORDRE=join '|',sort{length($b)<=>length($a)} @W[1..$#W];
my @N=qw(x x གཉིས གསུམ བཞི ལྔ དྲུག བདུན བརྒྱད དགུ བཅུ བཅུ་གཅིག བཅུ་གཉིས བཅུ་གསུམ བཅུ་བཞི བཅོ་ལྔ བཅུ་དྲུག བཅུ་བདུན བཅོ་བརྒྱད བཅུ་དགུ ཉི་ཤུ);
my %NUM=map{$N[$_]=>$_}2..$#N; my $NUMRE=join '|',sort{length($b)<=>length($a)} keys %NUM;
open my $h,'<:utf8','seg.tsv'; my @s;
while(<$h>){ chomp; my ($l,$t)=split /\t/,$_,2;
  if ($t=~/^(.*་ལ་(?:$NUMRE)་(?:ལས|སྟེ|ཏེ))་(.+)$/) { push @s,[$l,$1],[$l,$2] } else { push @s,[$l,$t] } }
open $h,'<:utf8','heads.txt'; my (%node,@ids);
while(<$h>){ chomp; /^L(\d+) (\S+) (.*)$/ or next; my ($l,$id,$t)=($1,$2,$3); (my $p=$id)=~s/-0$//; next if $p=~/^I/ || $p eq '0';
  $t=~s/^($ORDRE)(?=་|$)་?//; $node{$p}={l=>$l,t=>$t,kids=>[]}; push @ids,$p }
$node{''}={l=>0,t=>'ROOT',kids=>[]};
for (@ids) { my @a=split /-/; pop @a; push @{$node{join '-',@a}{kids}},$_ }
sub syl { my $x=shift; $x=~s/འོ$//; my %h; $h{$_}=1 for grep { !/^(?:དང|པ|བ|སོ|ནོ|པའི|བའི|ལ|ཀྱི|གྱི|གི|$ORDRE)$/ } $x=~/([\x{f40}-\x{fbc}]+)/g; \%h }
sub sim { my ($a,$b)=(syl($_[0]),syl($_[1])); return 0 unless %$a && %$b; my $k=grep{$b->{$_}} keys %$a; my $m=keys %$a<keys %$b?keys %$a:keys %$b; $k/$m }
sub isT { $_[0]=~/^(?:$ORDRE)(?=་|$)/ }
sub names { my ($i,$n)=@_; my @r; my $j=$i+1;
  while (@r<$n && $j<=$#s) { my $t=$s[$j][1]; last if isT($t) && $t=~/་ནི$|་ལ་(?:$NUMRE)/; push @r,$t; $j++; last if $t=~/(?:འོ|་(?:སོ|ནོ|རོ|ངོ|གོ|དོ|ལོ|ཏོ))$/ }
  if (@r && @r<$n) { my @x=map { split /་དང་(?=.)/ } @r; @r=@x if @x==$n }
  return @r }
my %used; my @D;
for my $i (0..$#s) { my ($l,$t)=@{$s[$i]}; next unless $t=~/(?:^|་)ལ་($NUMRE)(?:་(?:སྟེ|ཏེ|ལས|དེ|ཡོད་དེ))?$/; my $n=$NUM{$1};
  my @nm=names($i,$n); (my $subj=$t)=~s/་?ལ་(?:$NUMRE).*$//; $subj=~s/^($ORDRE)་?//;
  my ($best,$bs)=(undef,0);
  for my $p (@ids) { my $nd=$node{$p}; next unless @{$nd->{kids}}; next if $nd->{l}>$l+1 || $nd->{l}<$l-60;
    next if $used{$p};
    my $hit=0; for my $x (@nm) { $hit++ if grep { sim($x,$node{$_}{t})>=0.6 } @{$nd->{kids}} }
    my $sc=@nm?$hit/@nm:0; $sc+=0.5 if length $subj && sim($subj,$nd->{t})>=0.6; $sc+=0.3 if @{$nd->{kids}}==$n;
    $sc-= ($l-$nd->{l})/600;
    ($best,$bs)=($p,$sc) if $sc>$bs }
  if (defined $best && $bs>=0.55) { $used{$best}=[$i,$n,\@nm]; push @D,[$i,$l,$n,$best,\@nm] } else { push @D,[$i,$l,$n,undef,\@nm] } }
my ($um,$cm)=(0,0);
open my $w,'>:utf8','v-unmatched.tsv'; open my $c,'>:utf8','v-count.tsv';
for (@D) { my ($i,$l,$n,$p,$nm)=@$_;
  if (!defined $p) { $um++; print $w "L$l\t$n\t$s[$i][1] >> ",join(' | ',@$nm),"\n" }
  elsif (@{$node{$p}{kids}}!=$n) { $cm++; print $c "L$l\tsays $n, headings ",scalar(@{$node{$p}{kids}}),"\t$p (L$node{$p}{l}) $node{$p}{t}\t>> ",join(' | ',@$nm)," || ",join(' | ',map{$node{$_}{t}} @{$node{$p}{kids}}),"\n" } }
open my $u,'>:utf8','v-nodecl.tsv'; my $nd=0;
for my $p (@ids) { next unless @{$node{$p}{kids}} && !$used{$p}; $nd++; print $u "L$node{$p}{l}\t$p\t$node{$p}{t}\t>> ",join(' | ',map{$node{$_}{t}} @{$node{$p}{kids}}),"\n" }
open my $a,'>:utf8','v-unattested.tsv'; my $na=0;
my %L; open $h,'<:utf8','source-snapshot.md'; my $k=0; while(<$h>){ $k++; next if /^#/; tr/\x{f0c}\x{a0}/\x{f0b} /; $L{$k}=$_ }
for my $p (@ids) { my $t=$node{$p}{t}; my $l=$node{$p}{l}; my $win=join '',map{$L{$_}//''} ($l-80>0?$l-80:1)..$l+12;
  (my $x=$t)=~s/[།་\s]+$//; (my $y=$win)=~s/\s//g; $x=~s/\s//g; next if index($y,$x)>=0;
  my $s=syl($t); my $w2=syl($win); my @miss=grep{!$w2->{$_}} keys %$s; next unless @miss; $na++; print $a "L$l\t$p\t$t\tmissing: @miss\n" }
print "declarations ",scalar(@D),", unmatched $um, count-differs $cm; parents without declaration $nd; names with syllables absent nearby $na\n";
