use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my @W=qw(x དང་པོ གཉིས་པ གསུམ་པ བཞི་པ ལྔ་པ དྲུག་པ བདུན་པ བརྒྱད་པ དགུ་པ བཅུ་པ བཅུ་གཅིག་པ བཅུ་གཉིས་པ བཅུ་གསུམ་པ བཅུ་བཞི་པ བཅོ་ལྔ་པ བཅུ་དྲུག་པ བཅུ་བདུན་པ བཅོ་བརྒྱད་པ བཅུ་དགུ་པ ཉི་ཤུ་པ);
my %ORD=map{$W[$_]=>$_}1..$#W;
my $ORDRE=join '|',map{quotemeta} sort{length($b)<=>length($a)} keys %ORD;
my @N=qw(x x གཉིས གསུམ བཞི ལྔ དྲུག བདུན བརྒྱད དགུ བཅུ བཅུ་གཅིག བཅུ་གཉིས བཅུ་གསུམ བཅུ་བཞི བཅོ་ལྔ བཅུ་དྲུག བཅུ་བདུན བཅོ་བརྒྱད བཅུ་དགུ ཉི་ཤུ);
my %NUM=map{$N[$_]=>$_}2..$#N;
my $NUMRE=join '|',map{quotemeta} sort{length($b)<=>length($a)} keys %NUM;
open my $h,'<:utf8','seg.tsv'; my @s;
while(<$h>){ chomp; my ($l,$t)=split /\t/,$_,2;
  if ($t=~/^(.*་ལ་(?:$NUMRE)་(?:ལས|སྟེ|ཏེ))་(.+)$/) { push @s,[$l,$1],[$l,$2] } else { push @s,[$l,$t] } }
my %fix; if (-e 'fix.tsv') { open my $f,'<:utf8','fix.tsv'; while(<$f>){ chomp; next if /^#/ || !/\S/; my ($i,@r)=split /\t/; $fix{$i}=\@r } }
sub isT { $_[0]=~/^($ORDRE)(?=་|$)(.*)$/ or return; my ($o,$rest)=($ORD{$1},$2); return ($o,$rest) }
sub clean { my $n=shift; $n=~s/་?དང$//; $n=~s/འོ$//; $n=~s/་(?:སོ|ནོ|རོ|ངོ|གོ|དོ|ལོ|ཏོ)$//; $n=~s/་?དང$//; $n=~s/^($ORDRE)་(?=.)//; $n }
sub final { $_[0]=~/(?:འོ|་(?:སོ|ནོ|རོ|ངོ|གོ|དོ|ལོ|ཏོ))$/ }
sub names { my ($i,$n)=@_; my @r; my $j=$i+1;
  while (@r<$n && $j<=$#s) { my $t=$s[$j][1]; last if isT($t) && $t=~/་ནི$|་ལ་(?:$NUMRE)/; last if length($t)>260; push @r,$t; $j++; last if final($t) }
  if (@r && @r<$n) { my @x=map { split /་དང་(?=.)/ } @r; @r=@x if @x==$n }
  return ([map{clean($_)}@r],$j) }
my $root={name=>'ROOT',kids=>undef,line=>0,i=>-1}; my @st=($root); my @log;
sub declare { my ($nd,$n,$i)=@_; my ($nm,$j)=names($i,$n); my @k;
  push @k,{name=>$nm->[$_]//'?',pos=>$_+1,taken=>0} for 0..$n-1;
  $nd->{kids}=\@k; $nd->{decl}=$s[$i][0]; push @log,"COUNT\t$i\tL$s[$i][0]\tdeclared $n, names ".scalar(@$nm).": $s[$i][1] >> @$nm" if @$nm!=$n }
sub same { my ($a,$b)=@_; return 0 unless length $a && length $b; index($a,$b)>=0 || index($b,$a)>=0 }
sub take { my ($lvl,$k,$i)=@_; splice @st,$lvl+1; my $c=$st[$lvl]{kids}[$k-1]; $c->{taken}++; $c->{line}=$s[$i][0]; $c->{i}=$i; push @st,$c; $c }
for my $i (0..$#s) { my ($l,$t)=@{$s[$i]};
  if (my $f=$fix{$i}) { my $op=$f->[0]; next if $op eq 'skip';
    if ($op eq 'set') { $t=$f->[1]; $s[$i][1]=$t } }
  my $num; $num=$NUM{$1} if $t=~/(?:^|་)ལ་($NUMRE)(?:་(?:སྟེ|ཏེ|ལས|དེ|ཡོད་དེ))?$/;
  my ($o,$rest)=isT($t); my $T = defined $o && ($num || $t=~/་ནི$/ || $t=~/^(?:$ORDRE)$/);
  if ($T) {
    (my $nm=$rest)=~s/^་//; if($num){ $nm=~s/་?ལ་(?:$NUMRE)(?:་(?:སྟེ|ཏེ|ལས|དེ|ཡོད་དེ))?$// } else { $nm=~s/་?ནི$// } $nm=~s/^ལ$//;
    my $hit;
    if (length $nm) { for (my $v=$#st;$v>=0;$v--) { my $k=$st[$v]{kids} or next; next if $o>@$k; if (!$k->[$o-1]{taken} && same($k->[$o-1]{name},$nm)) { $hit=$v; last } } }
    if (!defined $hit) { for (my $v=$#st;$v>=0;$v--) { my $k=$st[$v]{kids} or next; next if $o>@$k; next if $k->[$o-1]{taken}; next if $o>1 && !$k->[$o-2]{taken}; $hit=$v; last } }
    if (!defined $hit) { push @log,"NOHIT\t$i\tL$l\t$t"; next }
    push @log,"NAME\t$i\tL$l\t'$nm' vs declared '$st[$hit]{kids}[$o-1]{name}'" if length $nm && !same($st[$hit]{kids}[$o-1]{name},$nm);
    my $c=take($hit,$o,$i); declare($c,$num,$i) if $num;
  } elsif ($num) {
    my $top=$st[-1]; (my $nm=$t)=~s/་?ལ་(?:$NUMRE).*$//;
    if (length $nm && $top->{kids}) { my ($k)=grep{!$_->{taken} && same($_->{name},$nm) && length($nm)>8} @{$top->{kids}}; if ($k) { $k->{taken}++; $k->{line}=$l; $k->{i}=$i; push @st,$k; declare($k,$num,$i); next } }
    if (!$top->{kids}) { declare($top,$num,$i) } else { push @log,"DECL2\t$i\tL$l\t[$top->{name}] $t" }
  }
}
# report
my ($cnt,$miss)=(0,0); my @out;
sub walk { my ($nd,$pre,$d)=@_; for my $c (@{$nd->{kids}||[]}) { my $num=$pre eq ''?$c->{pos}:"$pre.$c->{pos}"; $cnt++; if(!$c->{taken}){$miss++; push @log,"UNTAKEN\t$c->{pos}\tL$nd->{decl}\t$num $c->{name} (parent $nd->{name})"} push @out,join("\t",$num,"L$c->{line}",$c->{i}//'',$c->{name}); walk($c,$num,$d+1) } }
walk($root,'',0);
open my $w,'>:utf8','raw-tree.tsv'; print $w "$_\n" for @out; open my $x,'>:utf8','log.tsv'; print $x "$_\n" for @log;
my %t; $t{(split /\t/)[0]}++ for @log; print "nodes $cnt untaken $miss; ",join(' ',map{"$_=$t{$_}"} sort keys %t),"\n";
