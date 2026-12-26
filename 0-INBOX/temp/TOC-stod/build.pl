use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my @ord = map {$_} qw(དང་པོ གཉིས་པ གསུམ་པ བཞི་པ ལྔ་པ དྲུག་པ བདུན་པ བརྒྱད་པ དགུ་པ བཅུ་པ བཅུ་གཅིག་པ བཅུ་གཉིས་པ བཅུ་གསུམ་པ བཅུ་བཞི་པ བཅོ་ལྔ་པ བཅུ་དྲུག་པ བཅུ་བདུན་པ བཅོ་བརྒྱད་པ བཅུ་དགུ་པ ཉི་ཤུ་པ);
my $O=join '|', sort { length($b)<=>length($a) } @ord;
sub shad { my $s=shift; $s=~s/[་།\s]+$//; return $s if $s=~/[ཀགཤ]$/; return $s."་།" if $s=~/ང$/; "$s།" }
my (%name,%kids,%ln);
sub par { my $i=shift; $i=~/^(.*)-[^-]+$/ ? $1 : '' }
sub put { my ($id,$n)=@_; die "dup $id" if exists $name{$id}; $name{$id}=$n; push @{$kids{par($id)}},$id }
open my $h,'<:utf8','heads.txt';
while(<$h>){ chomp; /^L(\d+) (\S+) (.*)$/ or die "bad $_"; my ($l,$i,$t)=($1,$2,$3); $i=~s/-0$//; next if $i eq '0';
  $t=~s/^(?:$O)(?=་|།|\s|$)[་\s]*//; put($i,$t); $ln{$i}=$l }
my $from_file = keys %name;
sub X { my $s=shift; $s=~s/^~/3-2-2-1-1-1-2-2-3-/; die "no node $s" unless exists $name{$s}; $s }
# wording fixes, all from the body text
my %tens=(1=>'དང་པོ',2=>'གཉིས་པ',3=>'གསུམ་པ',4=>'བཞི་པ',5=>'ལྔ་པ',6=>'དྲུག་པ',7=>'བདུན་པ',8=>'བརྒྱད་པ',9=>'དགུ་པ');
for (1..9) { my $i=X("~2-$_"); die "not ten $i $name{$i}" unless $name{$i}=~/^བཅུ་ཚན/; $name{$i}="བཅུ་པ་$tens{$_}" }
$name{X('~1-2-4-1-2')}='འཐག་པ་བསྐྱེད་པ';
$name{X('~2-9-4-1-2')}='ཡན་ལག་གི་མཚན་ཉིད';
$name{X('~2-8-3-5-2-1-1')}='ཡན་ལག་གི་མཚན་ཉིད';
# divisions announced in the body but without a heading in the file
my $added=0; my @added;
sub nextseg { my $p=shift; my $m=0; for (@{$kids{$p}||[]}) { /([^-]+)$/; $m=$1 if $1>$m } int($m)+1 }
sub add { my ($p,$n)=@_; my $id="$p-".nextseg($p); put($id,$n); $added++; push @added,$id; $id }
sub pair { my ($p,$gz,$move)=@_; $p=X($p); my @old=@{$kids{$p}||[]};
  die "$p already has kids: @name{@old}" if @old && !$move;
  die "$p has no kids to move" if $move && !@old;
  $kids{$p}=[];
  my $s="$p-0.1"; put($s,'སྤྱི་དོན'); my $g="$p-0.2"; put($g,'གཞུང་དོན'); $added+=2; push @added,$s,$g;
  # existing sub-divisions of the general/text exposition go under the text exposition
  for my $o (@old) { $o=~/([^-]+)$/; renum($o,"$g-$1"); }
  add($g,$_) for @{$gz||[]};
}
sub renum { my ($old,$new)=@_; my @c=@{delete $kids{$old}||[]}; put($new,delete $name{$old}); $ln{$new}=delete $ln{$old} if exists $ln{$old}; for (@c) { /([^-]+)$/; renum($_,"$new-$1") } }
pair($_) for qw(~1-2-1-1-1-1-3-1-1-2 ~1-2-1-1-1-2-2-1-1 ~1-2-1-1-1-2-2-2-1-1 ~1-2-1-1-1-2-2-2-1-2 ~1-2-1-1-1-2-2-2-2-2
  ~1-2-1-1-2-1-1-1-1-2 ~1-2-1-1-2-1-1-2 ~1-2-1-1-2-1-2-2);
pair('~1-2-1-2-1',['རྣམ་གཞག','བསླབ་བྱ']);
pair($_) for qw(~1-2-1-2-2 ~1-2-2-1-2-2 ~1-2-2-2 ~1-2-2-3 ~1-2-4-1-1 ~1-2-4-1-2);
my $bd=add(X('~1-2-4-4-2-2'),'བདག་གིར་བྱེད་པ'); { my $s=add($bd,'སྤྱི་དོན'); add($bd,'གཞུང་དོན') }
pair($_) for qw(~2-1-3-3-2 ~2-3-1-1-2 ~2-3-1-2 ~2-3-1-3-2 ~2-3-2-1 ~2-3-2-2 ~2-3-3-1-2 ~2-3-3-2 ~2-3-4-1 ~2-3-4-2 ~2-3-5
  ~2-4-1-4-1-3 ~2-4-1-4-1-4 ~2-4-1-4-2 ~2-4-3 ~2-4-4-2-5);
pair('~2-5-1-1',['མདོར་བསྟན','རྒྱས་བཤད']);
pair($_) for qw(~2-5-4-2 ~2-5-5-2 ~2-5-6 ~2-6-1-1);
pair('~2-6-1-2-3',[],1);
pair($_) for qw(~2-6-1-3 ~2-7-3-2-2 ~2-7-3-3);
pair('~2-7-4',[],1);
pair('~2-8-3-3',['ཡན་ལག་གི་མཚན་ཉིད','སེལ་བ']);
pair($_) for qw(~2-9-4-1-2 ~2-9-4-2 3-2-2-1-1-1-2-2-4-2-1-2);
add(X('3-2-2-1-1-1-2-2-2-1-1-1-1-2-2-2'),'ཡན་ལག་གི་མཚན་ཉིད');
add(X('~1-2-1-1-2-1-1-3'),'གཞུང་དོན');
add(X('~1-2-5'),'ལྟུང་མེད');
add(X('~2-7-1-2-2'),'ཡན་ལག་གི་མཚན་ཉིད');
add(X('~2-8-3-4-2-2-1'),'ཡན་ལག་གི་མཚན་ཉིད');
add(X('3-2-2-1-1-2-2-2-1-2-2-2-4'),'ཡན་ལག་གི་མཚན་ཉིད');
add(X('3-2-2-1-1-2-2-2-1-2-4'),'རྣམ་གཞག');
# emit
open my $o,'>:utf8','tree.md'; my $n=0; my %depth; my $maxd=0;
sub walk { my ($p,$num,$d)=@_; my $k=0; our ($last,$bad);
  for my $id (sort { ($a=~/([^-]+)$/)[0] <=> ($b=~/([^-]+)$/)[0] } @{$kids{$p}||[]}) { $k++; my $m=$num eq ''?$k:"$num.$k";
    my $label=$num eq ''?"$m.":$m; die "empty $id" unless $name{$id}=~/\S/;
    print $o ('   ' x $d),"* $label ",shad($name{$id}),"\n"; $n++; if($ln{$id}){ if($ln{$id}<($last||0)){ $bad++; print "out of order L$ln{$id} $m $name{$id}\n" } $last=$ln{$id} } $depth{$d+1}++; $maxd=$d+1 if $d+1>$maxd; walk($id,$m,$d+1) } }
walk('','',0);
print "from file $from_file, added $added, written $n, total ",scalar(keys %name),", max depth $maxd\n";
print join(' ',map{"$_:$depth{$_}"} sort{$a<=>$b} keys %depth),"\n";
# list of added entries, grouped under their parent, with the body line of the nearest heading
{ open my $af,'>:utf8','added.md';
  sub rep { my ($p,$num,$line)=@_; my $k=0; my @here;
    for my $id (sort { ($a=~/([^-]+)$/)[0] <=> ($b=~/([^-]+)$/)[0] } @{$kids{$p}||[]}) { $k++; my $m=$num eq ''?$k:"$num.$k"; push @here,[$id,$m] }
    my @new=grep{!exists $ln{$_->[0]}} @here;
    if (@new && $p ne '' && exists $ln{$p}) { print $af "- `$num` ",shad($name{$p})," (L$ln{$p}) ← ",join(' ',map{shad($name{$_->[0]})} @new),"\n" }
    rep($_->[0],$_->[1]) for @here }
  rep('',''); }
