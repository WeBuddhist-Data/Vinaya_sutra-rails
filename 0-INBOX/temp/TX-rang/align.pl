use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-rang';
sub slurp { open my $h,'<:raw',shift or die; local $/; my $x=<$h>; utf8::decode($x); $x }
my @L=split /\n/,slurp("$d/source-snapshot.md"); s/\r$// for @L;
# commentary syllables (headings and front matter excluded)
my (@sy,@ln,@of,@en); my $fm=0;
for my $n (1..@L) { my $x=$L[$n-1]; if ($fm<2 && $x=~/^---\s*$/) { $fm++; next } next if $fm==1 || $x=~/^#/;
  while ($x=~/([\x{f40}-\x{fbc}\x{f00}]+)/g) { push @sy,$1; push @ln,$n; push @of,pos($x)-length($1); push @en,pos($x) } }
my %start; $start{"$ln[$_]:$of[$_]"}=$_ for 0..$#sy;
my @U; for (split /\n/,slurp("$d/units.tsv")) { s/\r$//; my($s,$id,$i,$t)=split /\t/,$_,4; $t=~s/\\n/ /g; push @U,{s=>$s,id=>$id,sy=>[$t=~/([\x{f40}-\x{fbc}\x{f00}]+)/g],t=>$t} }
my %pos;
for (split /\n/,slurp("$d/chain.txt")) { next unless /^S(\d+)\t\S+\tL(\d+)\t/; my $k=$1-1; my $l=$2; $pos{$k}=$l }
my %mm; for (split /\n/,slurp("$d/match.tsv")) { my($s,$n,$l)=split /\t/; $mm{substr($s,1)-1}=(split /,/,$l)[0] }
for my $k (keys %pos) { my $i=$start{$mm{$k}}; die "no start $k" unless defined $i; $pos{$k}={p=>$i,e=>$i+@{$U[$k]{sy}},sc=>1,how=>'A'} }
sub cite { my $e=shift; for my $j ($e..$e+1) { return 1 if $j<@sy && $sy[$j]=~/^(ཞེས|ཅེས|ཤེས|སྨོས|སོགས)$/ } return 0 }
# candidates of one sutra inside [lo,hi)
sub cands { my ($u,$lo,$hi)=@_; my $A=$u->{sy}; my $m=@$A; return () unless $m && $hi>$lo; my @c;
  my %has; $has{$_}=1 for @$A;
  if ($m<=3) { for my $i ($lo..$hi-$m) { next if grep { $sy[$i+$_] ne $A->[$_] } 0..$m-1; my $q=cite($i+$m);
      next unless $q || ($m==3); push @c,[$i,$i+$m,$q?0.95:0.6] } return @c>40?@c[0..39]:@c }
  # semi-global edit distance: column = text position, keep start of each path
  my @D=(0..$m); my @B=($lo) x ($m+1); my @end;
  for my $j ($lo..$hi-1) { my $c=$sy[$j]; my $diag=$D[0]; my $db=$B[0]; $D[0]=0; $B[0]=$j+1;
    for my $i (1..$m) { my ($old,$ob)=($D[$i],$B[$i]); my $v=$diag+($A->[$i-1] eq $c?0:1); my $b=$db;
      if ($old+1<$v) { $v=$old+1; $b=$ob } if ($D[$i-1]+1<$v) { $v=$D[$i-1]+1; $b=$B[$i-1] }
      $D[$i]=$v; $B[$i]=$b; $diag=$old; $db=$ob }
    push @end,[$B[$m],$j+1,1-$D[$m]/$m] if $D[$m]/$m<=0.3 }
  my %best; for (@end) { my $s=$_->[2]+(cite($_->[1])?0.05:0); my $k=$_->[0]; $best{$k}=[$k,$_->[1],$s] if !$best{$k} || $best{$k}[2]<$s }
  @c=values %best;
  if (!@c && $m>=6) { # a quoted part of a long sutra
    my $need=$m>=10?5:4; my %at; push @{$at{$A->[$_]}},$_ for 0..$m-1; my %run;
    for my $j ($lo..$hi-1) { my %now; for my $i (@{$at{$sy[$j]}||[]}) { my $len=($run{$i-1}//0)+1; $now{$i}=$len;
          if ($len>=$need && ($len>=$m*0.45 || cite($j+1))) { my $s=$j+1-$len; my $sc=0.3+0.4*$len/$m+(cite($j+1)?0.1:0); $best{$s}=[$s,$j+1,$sc] if !$best{$s} || $best{$s}[2]<$sc } } %run=%now }
    @c=values %best }
  @c=sort { $a->[0]<=>$b->[0] } @c; @c=(sort { $b->[2]<=>$a->[2] || $a->[0]<=>$b->[0] } @c)[0..39] if @c>40; return sort { $a->[0]<=>$b->[0] } @c }
sub fill { my $how=shift; my @k=sort { $a<=>$b } keys %pos; my @bounds=([-1,0],(map { [$_,$pos{$_}{p}] } @k),[scalar(@U),scalar(@sy)]); my $added=0;
  for my $x (0..$#bounds-1) { my ($i,$p)=@{$bounds[$x]}; my ($j,$q)=@{$bounds[$x+1]}; next if $j-$i<2;
    my $lo=$i<0?0:$pos{$i}{e}; my $hi=$j>=@U?@sy:$q; next if $hi<=$lo;
    my @gap=($i+1..$j-1); my @list; for my $k (@gap) { for my $c (cands($U[$k],$lo,$hi)) { push @list,{k=>$k,p=>$c->[0],e=>$c->[1],sc=>$c->[2],w=>$c->[2]*($c->[2]>0.5?@{$U[$k]{sy}}:2)} } }
    next unless @list;
    @list=sort { $a->{k}<=>$b->{k} || $a->{p}<=>$b->{p} } @list; my $best;
    for my $n (0..$#list) { my $c=$list[$n]; $c->{tot}=$c->{w}-($c->{p}-$lo)*1e-6; $c->{prev}=undef;
      for my $m (0..$n-1) { my $o=$list[$m]; next unless $o->{k}<$c->{k} && $o->{e}<=$c->{p}+1;
        my $v=$o->{tot}+$c->{w}; if ($v>$c->{tot}) { $c->{tot}=$v; $c->{prev}=$o } }
      $best=$c if !$best || $c->{tot}>$best->{tot} }
    for (my $c=$best;$c;$c=$c->{prev}) { $pos{$c->{k}}={p=>$c->{p},e=>$c->{e},sc=>$c->{sc},how=>$how}; $added++ } }
  return $added }
print "anchors ",scalar(keys %pos),"\n";
for my $r ('B','C','D') { my $n=fill($r); print "round $r added $n\n"; last unless $n }
open my $o,'>:utf8',"$d/align.tsv" or die;
for my $k (0..$#U) { my $h=$pos{$k}; print $o join("\t",$U[$k]{s},$h?($ln[$h->{p}],$of[$h->{p}],$h->{p},$h->{e},sprintf('%.2f',$h->{sc}),$h->{how}):('','','','','','U')),"\n" }
my $f=keys %pos; my @run; my $c=0; for (0..$#U) { if ($pos{$_}) { push @run,$c if $c; $c=0 } else { $c++ } } push @run,$c if $c;
my %h; $h{$_==1?'1':$_<=3?'2-3':$_<=10?'4-10':$_<=30?'11-30':'31+'}++ for @run;
printf "placed %d of %d; unplaced %d in %d runs; run sizes: %s\n",$f,scalar(@U),@U-$f,scalar(@run),join(' ',map{"$_=$h{$_}"}sort keys %h);
