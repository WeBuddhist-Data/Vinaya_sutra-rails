use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub lines { open my $h,'<:utf8',shift or die; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines('source-snapshot.md');
my @nodes; my $seq=0;
# containers: level | attest line | start | end | name
for (lines('containers.txt')) { next unless /\S/ && !/^#/; my ($lv,$at,$s,$e,$name)=split /\|/;
  push @nodes,{lv=>$lv,at=>$at,s=>$s,e=>$e,name=>$name,c=>1,seq=>$seq++} }
my @cont=grep {$_->{c}} @nodes;
# vibhanga rows
my @rows; for my $k (1..8) { for (lines("c$k.tsv")) { next unless /\S/; my ($ln,$t,$lv,$name)=split /\t/; (my $l=$ln)=~s/L//; push @rows,{s=>$l,at=>$l,t=>$t,lv=>$lv,name=>$name,seq=>$seq++} } }
@rows=grep { $_->{s}>=814 && $_->{s}<=4357 && $_->{lv}>=3 } @rows;
my %drop=map {$_=>1} qw(1549 1739 1873 1875 2749 2875 2877 2917 3037 3867);
@rows=grep { my $r=$_; !( $drop{$r->{s}} && !($r->{s}==1549 && $r->{t} eq 'END' && $r->{lv}>3) )
   && $r->{t} ne 'LIST'
   && !($r->{s}==1827) && !($r->{t} eq 'ITEM' && $r->{s}>=1827 && $r->{s}<=1833)
   && !($r->{s}>=3941 && $r->{s}<=3963 && ($r->{t} eq 'ITEM' || $r->{name}=~/ཐུན་མོང|སོ་སོར་རྟོགས/))
   && !($r->{s}>=4049 && $r->{s}<=4345 && ($r->{t} eq 'ITEM' || $r->{lv}>3))
   && !($r->{t} eq 'START' && $r->{name}=~/^(བསླབ་པའི་གཞི་གསུམ་པ|ལྟུང་བྱེད་བཞི་པ|ལྔ་པ)$/) } @rows;
# zhu-ba closings that follow a rule closing stay siblings
for (@rows) { $_->{lv}=3 if $_->{s}==1767 || $_->{s}==1803; $_->{lv}=4 if $_->{s}==3091 || $_->{s}==3165 }
# merge a START with the closing of the same rule
my @keep; for my $i (0..$#rows) { my $r=$rows[$i];
  if ($r->{t} eq 'START' && $r->{s}!=1417 && $r->{s}!=1625) { my $j=$i+1; $j++ while $j<=$#rows && $rows[$j]{lv}>$r->{lv};
    if ($j<=$#rows && $rows[$j]{t} eq 'END' && $rows[$j]{lv}==$r->{lv} && $rows[$j]{s}-$r->{s}<= 400) { push @keep,{%$r, t=>'BREAK'}; next } } push @keep,$r }
# inside an offence class every row goes one level deeper
for my $r (@keep) { $r->{lv}++ if grep { $_->{cls} // ($_->{lv}==3 && $_->{name}=~/རྣམས$/ && $r->{s}>=$_->{s} && $r->{s}<=$_->{e}) } @cont;
  # the four later nun lhag-ma and the four admonition lhag-ma
  $r->{lv}++ if ($r->{s}>=1829 && $r->{s}<=1835) }
for (@keep) { if ($_->{s}==941) { $_->{name}='མ་བྱིན་པར་ལེན་པའི་ཕམ་པར་གྱུར་པ'; $_->{at}=1137 } }
push @nodes,@keep;
@nodes=sort { $a->{s}<=>$b->{s} || (($b->{c}?1:0)<=>($a->{c}?1:0)) || ($a->{c}? $a->{lv}<=>$b->{lv} : 0) || $a->{seq}<=>$b->{seq} } @nodes;
my $root={lv=>-1,kids=>[]}; my @open=($root);
for my $n (@nodes) { $n->{kids}=[];
  pop @open while @open>1 && ($open[-1]{lv}>=$n->{lv} || $n->{s}>$open[-1]{e});
  my $p=$open[-1];
  next if !$n->{c} && $n->{t} eq 'BREAK';
  if (!$n->{c} && $n->{t} eq 'END') { while (@{$p->{kids}} && !$p->{kids}[-1]{c} && $p->{kids}[-1]{lv}>$n->{lv}) { unshift @{$n->{kids}}, pop @{$p->{kids}} } }
  push @{$p->{kids}},$n;
  if ($n->{c}) { push @open,$n } elsif ($n->{t} eq 'START') { $n->{e}=$p->{e}; push @open,$n } }
sub norm { my $s=shift; $s=~tr/\x{f0c}\x{a0}/\x{f0b} /; $s=~s/[། ]//g; $s=~s/་+$//; $s }
sub shad { my $s=shift; $s=~s/[་། ]+$//; return $s if $s=~/[ཀགཤ]$/; return $s."་།" if $s=~/ང$/; "$s།" }
my ($count,$bad,@md,@ref)=(0,0);
sub walk { my ($node,$pre,$d)=@_; my $i=0; for my $k (@{$node->{kids}}) { $i++; my $num=$pre eq ''?"$i":"$pre.$i"; $count++;
    if (index(norm($L[$k->{at}-1]),norm($k->{name}))<0) { print "NOT IN L$k->{at}: $k->{name}\n"; $bad++ }
    push @md, ('   ' x $d)."* $num".($d?'':'.')." ".shad($k->{name}); push @ref,"$num\tL$k->{at}\t".($k->{c}?'-':$k->{t})."\t".shad($k->{name}); walk($k,$num,$d+1) } }
walk($root,'',0);
open my $w,'>:utf8','tree.md'; print $w "$_\n" for @md; open my $x,'>:utf8','tree-ref.tsv'; print $x "$_\n" for @ref;
print "entries $count, not-found $bad\n";
