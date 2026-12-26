use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $O=join '|', sort { length($b)<=>length($a) } qw(དང་པོ གཉིས་པ གསུམ་པ བཞི་པ ལྔ་པ དྲུག་པ བདུན་པ བརྒྱད་པ དགུ་པ བཅུ་པ བཅུ་གཅིག་པ བཅུ་གཉིས་པ བཅུ་གསུམ་པ བཅུ་བཞི་པ);
sub shad { my $s=shift; $s=~s/[་།\s]+$//; return $s if $s=~/[ཀགཤ]$/; return $s."་།" if $s=~/ང$/; "$s།" }
# nodes: {name, line, kids}
my %byid; my %byline; my @top;
open my $h,'<:utf8','heads.txt';
while(<$h>){ chomp; /^L(\d+) (\S+) (.*)$/ or die "bad $_"; my ($l,$i,$t)=($1,$2,$3); $i=~s/-0$//;
  $t=~s/^(?:$O)(?=་|།|\s|$)[་\s]*//; die "empty L$l" unless $t=~/[\x{f40}-\x{f6c}]/;
  my $n={name=>$t,line=>$l,kids=>[]}; $byid{$i}=$n; $byline{$l}=$n;
  if ($i=~/^(.*)-(\d+)$/) { die "no parent $i" unless $byid{$1}; push @{$byid{$1}{kids}},$n } else { push @top,$n } }
die "top ",scalar @top unless @top==6;
my @added;
sub add { my ($p,$name)=@_; my $n={name=>$name,kids=>[],added=>1}; push @{$p->{kids}},$n; push @added,$n; $n }
sub at { my ($l,$re)=@_; my $n=$byline{$l} or die "no heading L$l"; die "L$l is $n->{name}" unless $n->{name}=~$re; die "L$l already has kids" if @{$n->{kids}}; $n }
{ my $p=at(260,qr/མ་རྫོགས་པ་གསུམ/); add($p,'དངོས་བླངས་ལ་ཅིར་འགྱུར'); add($p,'ཕྱོགས་མཐུན་ལ་ཅིར་འགྱུར') }
{ my $p=at(4080,qr/ཉེས་པའི་ངོ་བོ་ཤེས་པ/); add($p,'རྩོད་པའི་དབྱེ་བ'); my $z=add($p,'ཞི་བྱེད་དངོས');
  my $m=add($z,'མདོར་བསྟན');
  add($m,'ཕྱིར་འཕྲོས་པ་མེད་པ་ལས་འཁྲུག་ལོང་དུ་གྱུར་པའི་འོག་ཏུ་ལྟུང་བ་ཕྱིར་བཅོས་པ');
  add($m,'ཉི་ཚེ་བ་ལས་འཁྲུག་ལོང་དུ་གྱུར་པའི་འོག་ཏུ་ཕྱིར་བཅོས་པ');
  add($m,'དགེ་འདུན་མཐའ་དག་དང་འབྲེལ་བ་ལས་འཁྲུག་ལོང་དུ་གྱུར་པའི་འོག་ཏུ་ལྟུང་བ་ཕྱིར་བཅོས་པ');
  my $r=add($z,'རྒྱས་བཤད'); add($r,'རྩྭ་བཀྲམ་པས་ཞི་བར་བྱ་བ') }
# the added names must occur in the body, in order
{ open my $s,'<:utf8','source-snapshot.md'; my $all=join '',grep{!/^#/}<$s>; $all=~tr/\x{f0c}\x{a0}/\x{f0b} /;
  for (@added) { die "not in body: $_->{name}" unless index($all,$_->{name})>=0 } }
# the chain of the upper volume above these sections
my @chain=(['3','གཞུང་གི་དོན'],['3.2','གཞུང་དོན་དངོས'],['3.2.2','དེས་བསླབ་པར་བྱ་བའི་མཚན་ཉིད'],['3.2.2.1','སྤང་བའི་བསླབ་བྱ'],
 ['3.2.2.1.1','སྡེ་ལྔ་སོ་སོའི་མཚན་ཉིད'],['3.2.2.1.1.2','དགེ་སློང་མའི་སྡེ་ལྔ་བྱེ་བྲག་ཏུ་བཤད་པ'],['3.2.2.1.1.2.2','ངོ་བོ་རྒྱས་པར་བཤད་པ'],
 ['3.2.2.1.1.2.2.3','ལྟུང་བྱེད་ཀྱི་སྡེ'],['3.2.2.1.1.2.2.3.2','བཤགས་པ་ཙམ་དང་འབྲེལ་བ་ལྟུང་བྱེད་འབའ་ཞིག་པ']);
# the chain must match the upper volume tree exactly
{ open my $u,'<:utf8','../TOC-stod/tree.md' or die; my %u; while(<$u>){ /^\s*\* (\S+?)\.? (.*?)\s*$/ and $u{$1}=$2 }
  for (@chain) { die "chain mismatch $_->[0]: ".($u{$_->[0]}//'?') unless ($u{$_->[0]}//'') eq shad($_->[1]) } }
my @at=('3.2.2.1.1.2.2.3.2.2','3.2.2.1.1.2.2.4','3.2.2.1.1.2.2.5','3.2.2.1.2','3.2.2.2','4');
open my $o,'>:utf8','tree.md'; my ($n,$max,%dep)=(0,0);
sub line { my ($num,$name)=@_; my @p=split /\./,$num; my $d=@p; my $label=$d==1?"$num.":$num;
  print $o ('   ' x ($d-1)),"* $label ",shad($name),"\n"; $n++; $max=$d if $d>$max }
my %num;
sub walk { my ($x,$num)=@_; line($num,$x->{name}); $num{$x}=$num; my $k=0; walk($_,"$num.".++$k) for @{$x->{kids}} }
my %ch=map{$_->[0]=>$_->[1]}@chain;
my %items=(%ch); $items{$at[$_]}=$top[$_] for 0..$#top;
sub key { join '.', map{sprintf '%03d',$_} split /\./,$_[0] }
for my $k (sort { key($a) cmp key($b) } keys %items) { my $v=$items{$k}; ref $v ? walk($v,$k) : line($k,$v) }
# list of added entries for the notes
open my $a,'>:utf8','added.md';
sub rep { my ($x)=@_; my @new=grep{$_->{added}} @{$x->{kids}};
  if (@new) { print $a "- `$num{$x}` ",shad($x->{name}),$x->{line}?" (L$x->{line})":""," ← ",join(' ',map{shad($_->{name})} @new),"\n" } rep($_) for @{$x->{kids}} }
rep($_) for @top;
print "file headings ",scalar(keys %byline),", added ",scalar @added,", chain ",scalar @chain,", written $n, max depth $max\n";
