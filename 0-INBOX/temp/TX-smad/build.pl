use strict; use warnings; use utf8; binmode STDOUT,':utf8';
# run from the vault root; writes nothing if any check fails
my $d='0-INBOX/temp/TX-smad';
sub slurp { my $f=shift; open my $h,'<:raw',$f or die "open $f\n"; local $/; my $x=<$h>; utf8::decode($x); $x }
sub enc { my $p=shift; utf8::encode($p); $p }
my ($csrc)=grep { /སྨད་ཆ/ } map { my $p=$_; utf8::decode($p); $p } glob('1-SOURCES/Commentaries/*.md');
my ($rsrc)=map { my $p=$_; utf8::decode($p); $p } glob('1-SOURCES/Text/*.md');
die "commentary changed since snapshot\n" unless slurp(enc($csrc)) eq slurp("$d/source-snapshot.md");
die "root changed since snapshot\n" unless slurp(enc($rsrc)) eq slurp("$d/root-snapshot.md");
my @S=split /\n/,slurp("$d/source-snapshot.md"),-1; my $crlf=grep { /\r$/ } @S; s/\r$// for @S;
my (@U,%idx,%blk,@ids);
for (split /\n/,slurp("$d/units.tsv")) { s/\r$//; my($s,$id,$i,$t)=split /\t/,$_,4; $t=~s/\\n/\n/g; my $n=substr($s,1)+0; $U[$n]={id=>$id,t=>$t}; push @ids,$id unless $blk{$id}; push @{$blk{$id}},$n }
my $total=$#U; our %R; do "./$d/ranges.pl" or die "ranges\n";
my (@rows,@err); my $next=$R{A}[2]; my ($pl,$po)=(0,0);
for my $k ('A'..'E') { for (split /\n/,slurp("$d/out-$k.tsv")) { s/\r$//; next unless /\S/; my($a,$b,$ln,$anc,$conf,$note)=split /\t/;
  my $i=substr($a,1)+0; my $j=substr($b,1)+0; (my $l=$ln)=~s/^L//; my $o=index($S[$l-1],$anc);
  push @err,"$k $a: anchor" if $o<0; push @err,"$k $a: sequence (expected $next)" unless $i==$next; $next=$j+1;
  push @err,"$k $a: order" if $l<$pl || ($l==$pl && $o<$po); ($pl,$po)=($l,$o);
  push @rows,{a=>$i,b=>$j,l=>$l,o=>$o,conf=>$conf,note=>$note//'',k=>$k} } }
push @err,"coverage ends at ".($next-1) unless $next==$R{E}[3]+1;
# rows meeting at one place become one group
my @G; for (@rows) { if (@G && $G[-1]{l}==$_->{l} && $G[-1]{o}==$_->{o}) { $G[-1]{b}=$_->{b} } else { push @G,{%$_} } }
if (@err) { print "$_\n" for @err; die scalar(@err)," problems; nothing written\n" }
my ($base)=$csrc=~m{([^/]+)\.md$}; my $dir="0-INBOX/$base";
my $splitrel="$dir/འདུལ་བ་མདོ་རྩ་བ། ཕྲེང་བ་སྨད་ཆ་དང་བསྟུན་པའི་དུམ་བུ།.md";
sub suffix { my $n=shift; $n<26 ? chr(97+$n) : chr(97+int($n/26)-1).chr(97+$n%26) }
my (%ins,@split,%cnt); $cnt{'1-666'}=1; my ($whole,$part)=(0,0); my @placed;
for my $g (@G) { my @links; my $n=$g->{a};
  while ($n<=$g->{b}) { my $id=$U[$n]{id}; my @b=@{$blk{$id}}; my $end=$b[-1]<$g->{b} ? $b[-1] : $g->{b};
    if ($n==$b[0] && $end==$b[-1]) { push @links,"![[$rsrc#^$id]]"; $whole++; push @placed,[$id,$n,$end,$g] }
    else { my $sid=$id.suffix($cnt{$id}++); my $t=join('',map { $U[$_]{t} } $n..$end); $t=~s/[\s\x{a0}]+$//; push @split,[$sid,$t,$id]; push @links,"![[$splitrel#^$sid]]"; $part++; push @placed,[$sid,$n,$end,$g] }
    $n=$end+1 }
  $ins{$g->{l}}{$g->{o}}=\@links }
# verify: every block is whole once, or its parts rejoin to the block text exactly
my %join; $join{$_->[2]}.=$_->[1]."\x01" for @split;
for my $id (keys %join) { my $orig=join('',map { $U[$_]{t} } grep { $_>=$R{A}[2] } @{$blk{$id}}); my $got=$join{$id}; s/[\s\x{a0}\x01]+//g for $orig,$got; die "split text differs $id\n" unless $orig eq $got }
my @out; my $done=0; my @warn;
for my $n (1..@S) { my $x=$S[$n-1]; my $at=$ins{$n};
  if (!$at) { push @out,$x; next }
  my @offs=sort { $a<=>$b } keys %$at; my $prev=0;
  for my $o (@offs) { if ($o>$prev) { my $seg=substr($x,$prev,$o-$prev); $seg=~s/[ \x{a0}\t]+$//; push @out,$seg if length $seg }
    elsif ($o==0 && $n>1 && $S[$n-2]=~/\S/) { push @warn,"L$n: inserted inside a block of lines; line above ends: ".substr($S[$n-2],-25) }
    push @out,'' if @out && $out[-1]=~/\S/; push @out,@{$at->{$o}},''; $done+=@{$at->{$o}}; $prev=$o }
  my $rest=substr($x,$prev); push @out,$rest if length $rest }
my @c; for (@out) { next if $_ eq '' && @c && $c[-1] eq ''; push @c,$_ }
my $text=join("\n",@c); $text=~s/\n+$//; $text.="\n";
die "lost embeds\n" unless $done==$whole+$part;
# commentary must be unchanged apart from white space and embeds
(my $x=$text)=~s/^!\[\[.*\]\]$//mg; (my $y=join("\n",@S))=~s/\s+//g; $x=~s/\s+//g; { my $p=$x; my $q=$y; s/\x{a0}//g for $p,$q; die "commentary text changed\n" unless $p eq $q }
mkdir enc($dir) unless -d enc($dir);
sub put { my ($f,$s)=@_; my $p=enc($f); die "exists $f\n" if -e $p && !$ENV{OVER}; open my $o,'>:raw',$p or die "$f $!"; utf8::encode($s); print $o $s }
my $sp="---\ntitle: \"འདུལ་བ་མདོ་རྩ་བ། ཕྲེང་བ་སྨད་ཆ་དང་བསྟུན་པའི་དུམ་བུ།\"\nsource_file: \"$rsrc\"\nstatus: draft\n---\n\n".join("\n\n",map { "$_->[1] ^$_->[0]" } @split)."\n";
if ($ENV{DRY}) { print "dry run\n" } else { put("$dir/$base-transcluded.md",$text); put($splitrel,$sp) }
open my $p,'>:utf8',"$d/placed.tsv" or die; print $p join("\t",$_->[0],sprintf('S%04d-S%04d',$_->[1],$_->[2]),"L$_->[3]{l}",$_->[3]{o},$_->[3]{conf},$_->[3]{k},$_->[3]{note}),"\n" for @placed;
open $p,'>:utf8',"$d/warn.txt" or die; print $p "$_\n" for @warn;
print "places ",scalar(@G),", embeds ",$whole+$part," (whole blocks $whole, parts $part), split blocks ",scalar(keys %cnt),", line-start warnings ",scalar(@warn),"\n";
my %cf; $cf{$_->{conf}}+=$_->{b}-$_->{a}+1 for @rows; print "sutras by confidence: ",join(' ',map{"$_=$cf{$_}"}sort keys %cf),"\n";
my @big=sort { ($b->{b}-$b->{a}) <=> ($a->{b}-$a->{a}) } @G; print "largest groups: ",join(', ',map { ($_->{b}-$_->{a}+1)."\@L$_->{l}" } @big[0..9]),"\n";
