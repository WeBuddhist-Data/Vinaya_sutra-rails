use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub lines { open my $h,'<:utf8',shift or die; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines('source-snapshot.md');
my %u; my @S; for (lines('units.tsv')) { my @f=split /\t/,$_,4; $u{$f[0]}=$f[3]; push @S,$f[0] }
my %a; for (lines('align.tsv')) { my ($s,$l,$o,$p,$e,$sc,$how)=split /\t/; $a{$s}={l=>$l,o=>$o} if $how ne 'U' }
my @runs; my $i=0; while ($i<@S) { if ($a{$S[$i]}) { $i++; next } my $j=$i; $j++ while $j<@S && !$a{$S[$j]}; push @runs,[$i,$j-1]; $i=$j }
my $per=int((@runs+3)/4); my @part=('A'..'D');
for my $k (0..3) { open my $w,'>:utf8',"$part[$k]-packet.txt";
  for my $n ($k*$per..($k+1)*$per-1) { last if $n>$#runs; my ($i,$j)=@{$runs[$n]};
    my $p=$i>0?$a{$S[$i-1]}:undef; my $q=$j<$#S?$a{$S[$j+1]}:undef;
    print $w "### RUN $n\n"; print $w "PREV $S[$i-1] $u{$S[$i-1]}\n" if $p;
    print $w "UNPLACED $S[$_] $u{$S[$_]}\n" for $i..$j; print $w "NEXT $S[$j+1] $u{$S[$j+1]}\n" if $q;
    my ($l1,$o1)=$p?($p->{l},$p->{o}):(1,0); my ($l2,$o2)=$q?($q->{l},$q->{o}):(scalar(@L),length($L[-1]));
    my @w; for my $l ($l1..$l2) { my $t=$L[$l-1]; next unless $t=~/\S/; my $x=$t;
      my @mk; push @mk,[$o1,'⟦PREV⟧'] if $p && $l==$l1; push @mk,[$o2,'⟦NEXT⟧'] if $q && $l==$l2;
      for (sort { $b->[0]<=>$a->[0] } @mk) { substr($x,$_->[0],0)=$_->[1] }
      if ($l==$l1 && $p && $o1>200) { $x='…'.substr($x,$o1-200) }
      if ($l==$l2 && $q && $l1!=$l2) { my $m=index($x,'⟦NEXT⟧'); $x=substr($x,0,$m+120).'…' if length($x)>$m+120 }
      if ($l==$l2 && $q && $l1==$l2) { my $m=index($x,'⟦NEXT⟧'); $x=substr($x,0,$m+120).'…' if length($x)>$m+120 }
      push @w,"L$l| $x" }
    my $win=join("\n",@w); $win=substr($win,0,2000)."\n   [... cut ...]\n".substr($win,-1400) if length($win)>3600;
    print $w "$win\n\n" } }
print "runs ",scalar(@runs),", per part $per\n";
