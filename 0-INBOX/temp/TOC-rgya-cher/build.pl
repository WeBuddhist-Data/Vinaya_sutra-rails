use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub lines { open my $h,'<:utf8',shift or die; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines('source-snapshot.md');
sub norm { my $s=shift; $s=~tr/\x{f0c}\x{a0}/\x{f0b} /; $s=~s/[། ]//g; $s=~s/་+$//; $s }
my @R;
for my $k (1..6) { for (lines("c$k.tsv")) { next unless /\S/; my ($ln,$t,$lv,$name)=split /\t/; (my $l=$ln)=~s/L//; push @R,{l=>$l,t=>$t,lv=>$lv,n=>$name} } }
sub row { my ($l,$t,$lv,$n,$at)=@_; return {l=>$l,t=>$t,lv=>$lv,n=>$n,at=>$at} }
my %item=map {$_=>1} qw(39 61 1645 1721 3394 3398 3402);
my @O; my $ind=0;
for my $r (@R) { my ($l,$t,$lv,$n)=@{$r}{qw(l t lv n)};
  next if $t eq 'LIST';
  next if $l==1050 && $t eq "END";
  next if $l==2726;
  next if $l==5031;
  $r->{t}="START" if $l==1721 && $t eq "END";   # closed by name but never formally opened
  next if $t eq 'ITEM' && !$item{$l};
  next if $l==484 && $t eq 'END' && $lv==1;          # main exposition closes; the chapter's supplements follow
  next if $l==1841 && $t eq 'END';                    # restatement, not a section
  next if $l==2428 && $t eq 'END' && $lv==3;          # joint closing of rules 6 and 7
  if ($l==2418 || $l==2462) { $r->{lv}=3 }            # shared zhu-ba of two rules: beside them
  if ($l==2428 && $lv==4) { $r->{lv}=3 }
  if ($l==2468) { $r->{lv}=3 }
  if ($l==2470 && $t eq 'START') { $r->{n}='བསྒོ་བ་ལས་འགྱུར་བའི་དགེ་འདུན་ལྷག་མ་བཞི་པོ་དེ་དག་གི་མཚན་ཉིད་ཐུན་མོང་བ'; $r->{at}=2498 }
  if ($l==2498 && $t eq 'END') { $r->{lv}=3 }
  if ($l==1118 && $t eq "END") { next }
  if ($l<1050 && $r->{lv}>=2) { $r->{lv}++ }
  if ($l==486 && $t eq "START") { $r->{at}=1118; $r->{n}="རབ་ཏུ་འབྱུང་བའི་གཞི་ཕྲན་ཚེགས་ལ་སོགས་པའི་སྐབས" }
  if ($l==1052) { $r->{lv}=2 }
  if ($l==1217) { $r->{lv}=1 } if ($l==1227) { $r->{lv}=1 } if ($l==1223) { $r->{lv}=2 }
  # rab-byung supplement: everything before the nuns' section belongs to the monks' section
  if ($l==1020) { $r->{lv}= $r->{n}=~/ཕྲན་ཚེགས/ ? 4 : 5 }
  # thirty spang-ba: below the heading "individual sections"
  if ($l>=2570 && $l<=3390 && $r->{lv}>=3 && !($l==2568) && $r->{n} ne 'སོ་སོའི་སྐབས') { $r->{lv}++ }
  if ($l==39 && $t eq "START" && $lv==1) { push @O,$r; push @O,row(39,"START",2,"དགེ་སློང་གི་སྐབས",1050); next }
  push @O,$r;
  if ($l==486 && $t eq 'START') { unshift @O,() }
  if ($l==674) { push @O,row(714,'START',4,'ལྷུང་བཟེད་ཀྱི་ཆོ་ག',798) }
  if ($l==1231 && $t eq 'START' && $lv==1) { push @O,row(1231,'START',2,'ཕམ་པར་འགྱུར་བ',2010) } }
# the alms-bowl rite opens after the bathing section and before its first closing
@O=map {$O[$_]} sort { $O[$a]{l}<=>$O[$b]{l} || $a<=>$b } 0..$#O;
my %generic=map {$_=>1} qw(སྐབས ཀྱི གི གྱི པའི བའི དགེ འདུན ལྷག མ ལྟུང བྱེད སྤང བ པ ལ དང སོགས པར འགྱུར ཕམ ནས འབྱུང);
sub dist { my %h; $h{$_}=1 for grep { !$generic{$_} } $_[0]=~/([\x{f40}-\x{fbc}]+)/g; \%h }
sub same { my ($a,$b)=(dist($_[0]),dist($_[1])); my $m=keys %$a < keys %$b ? keys %$a : keys %$b; return 1 unless $m; my $k=grep {$b->{$_}} keys %$a; $k>=0.5*$m }
my $root={lv=>0,kids=>[],n=>'',l=>0}; my @S=($root);
for my $r (@O) { my %nd=(lv=>$r->{lv},n=>$r->{n},at=>($r->{at}//$r->{l}),s=>$r->{l},t=>$r->{t},kids=>[]);
  if ($r->{t} ne 'END') { pop @S while @S>1 && $S[-1]{lv}>=$r->{lv}; push @{$S[-1]{kids}},\%nd; push @S,\%nd; next }
  pop @S while @S>1 && $S[-1]{lv}>$r->{lv};
  if (@S>1 && $S[-1]{lv}==$r->{lv}) { my $o=$S[-1];
    if (($r->{l}==2428||$r->{l}==3750||$r->{l}==4027||$r->{l}==4489) && $r->{lv}==3) { $o->{n}=$r->{n}; $o->{at}=$r->{l}; $o->{closed}=1; pop @S; next }
    if (same($o->{n},$r->{n}) || $r->{lv}<=2 || $r->{lv}>=4) { $o->{n}=$r->{n}; $o->{at}=$r->{l}; $o->{closed}=1; pop @S; next }
    print "mismatch L$r->{l} lv$r->{lv}: open '$o->{n}' (L$o->{s}) vs end '$r->{n}'\n"; pop @S }
  my @k=@{$S[-1]{kids}}; my @ad; while (@k && $k[-1]{lv}>$r->{lv}) { unshift @ad,pop @k }
  $nd{s}=@ad?$ad[0]{s}:$r->{l}; $nd{kids}=\@ad; $nd{closed}=1; $S[-1]{kids}=[@k,\%nd] }
sub shad { my $s=shift; $s=~s/[་། ]+$//; return $s if $s=~/[ཀགཤ]$/; return $s."་།" if $s=~/ང$/; "$s།" }
my ($count,$bad,@md,@ref,%depth)=(0,0);
sub walk { my ($node,$pre,$d)=@_; my $i=0; for my $k (@{$node->{kids}}) { $i++; my $num=$pre eq ''?"$i":"$pre.$i"; $count++; $depth{$d+1}++;
    if (index(norm($L[$k->{at}-1]),norm($k->{n}))<0) { print "NOT IN L$k->{at}: $k->{n}\n"; $bad++ }
    push @md, ('   ' x $d)."* $num".($d?'':'.')." ".shad($k->{n}); push @ref,"$num\tL$k->{at}\tL$k->{s}\t$k->{t}".($k->{closed}?'+':'')."\t".shad($k->{n}); walk($k,$num,$d+1) } }
walk($root,'',0);
open my $w,'>:utf8','tree.md'; print $w "$_\n" for @md; open my $x,'>:utf8','tree-ref.tsv'; print $x "$_\n" for @ref;
print "entries $count, not-found $bad; by depth: ",join(' ',map {"$_:$depth{$_}"} sort keys %depth),"\n";
