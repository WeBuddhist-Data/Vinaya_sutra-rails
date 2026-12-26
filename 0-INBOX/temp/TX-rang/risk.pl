use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub lines { open my $h,'<:utf8',shift or die; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines('source-snapshot.md'); my %u; for (lines('units.tsv')) { my @f=split /\t/,$_,4; $u{$f[0]}=$f[3] }
my @a; for (lines('align.tsv')) { my ($s,$l,$o,$p,$e,$sc,$how)=split /\t/; push @a,{s=>$s,l=>$l,o=>$o,p=>$p,e=>$e,sc=>$sc,how=>$how} }
my %ag; for my $k ('A'..'D') { for (lines("out-$k.tsv")) { $ag{(split /\t/)[0]}=1 } } for (lines('fix.tsv')) { $ag{(split /\t/)[0]}=1 }
for my $h (@a) { next if $h->{how} eq 'U'; my $n=()=$u{$h->{s}}=~/[\x{f40}-\x{fbc}\x{f00}]+/g; $h->{n}=$n;
  my $t=$L[$h->{l}-1]; my $rest=substr($t,$h->{o}); my $k=0; my $end=0; while ($rest=~/[\x{f40}-\x{fbc}\x{f00}]+/g) { if (++$k==$h->{e}-$h->{p}) { $end=pos($rest); last } }
  $h->{cite}= $end && substr($rest,$end,14)=~/(?:ཞེས|ཅེས|ཤེས་བྱ|སྨོས|སོགས)/ ? 1:0;
  $h->{strong}= ($h->{sc}>=0.9 && $n>=6) || ($h->{sc}>=1 && $n>=4) || ($h->{sc}>=0.9 && $h->{cite}) }
my @r; for my $i (0..$#a) { my $h=$a[$i]; next if $h->{how} eq 'U' || $h->{strong} || $ag{$h->{s}};
  my $j=$i-1; $j-- while $j>=0 && !($a[$j]{how} ne 'U' && $a[$j]{strong}); my $k=$i+1; $k++ while $k<@a && !($a[$k]{how} ne 'U' && $a[$k]{strong});
  my $span=($k<@a?$a[$k]{p}:0)-($j>=0?$a[$j]{e}:0); $h->{span}=$span; push @r,$h if $span>150 }
print scalar(grep {$_->{how} ne 'U' && !$_->{strong}} @a)," weak matches; ",scalar(@r)," weak and in a wide window\n";
my %h; $h{$_->{span}>1000?'>1000':$_->{span}>400?'400-1000':'150-400'}++ for @r; print "$_=$h{$_} " for sort keys %h; print "\n";
open my $w,'>:utf8','risk.tsv'; print $w join("\t",$_->{s},$_->{l},$_->{o},$_->{sc},$_->{span}),"\n" for @r;
# second-look packets (compact)
my %want=map { $_->{s}=>1 } @r; my @part=('E','F','G'); my $per=int((@r+2)/3);
sub snip { my ($h,$b,$f)=@_; my $t=$L[$h->{l}-1]; my $o=$h->{o}; my $s=$o>$b?$o-$b:0; "L$h->{l}: ".($s?'…':'').substr($t,$s,$o-$s)."⟦".substr($t,$o,$f) }
for my $x (0..2) { open my $p,'>:utf8',"$part[$x]-check.txt"; my %shown; my @c=grep defined, @r[$x*$per..($x+1)*$per-1];
  for my $c (@c) { my $i=substr($c->{s},1)-1; print $p "### $c->{s} (window $c->{span} syllables)\n";
    for my $m ($i-2..$i+2) { next if $m<0 || $m>$#a; my $h=$a[$m]; print $p ($m==$i?'CHECK ':'      '),"$h->{s} $u{$h->{s}}";
      print $p "   [now L$h->{l}".($h->{strong}?', reliable':'')."]" if $h->{how} ne 'U'; print $p "\n"; print $p "   AT ",snip($h,160,110),"\n" if $m==$i } } }
