use strict; use warnings; use utf8; binmode STDOUT,':utf8';
# run from the vault root; writes nothing if any check fails
my $d='0-INBOX/temp/TX-rang';
sub slurp { my $f=shift; open my $h,'<:raw',$f or die "open $f\n"; local $/; my $x=<$h>; utf8::decode($x); $x }
sub enc { my $p=shift; utf8::encode($p); $p }
my ($csrc)=grep { /རང་གི་རྣམ་པར་བཤད/ } map { my $p=$_; utf8::decode($p); $p } glob('1-SOURCES/Commentaries/*.md');
my ($rsrc)=map { my $p=$_; utf8::decode($p); $p } glob('1-SOURCES/Text/*.md');
die "commentary changed since snapshot\n" unless slurp(enc($csrc)) eq slurp("$d/source-snapshot.md");
die "root changed since snapshot\n" unless slurp(enc($rsrc)) eq slurp("$d/root-snapshot.md");
my @S=split /\n/,slurp("$d/source-snapshot.md"),-1; s/\r$// for @S;
my (@U,%blk);
for (split /\n/,slurp("$d/units.tsv")) { s/\r$//; my($s,$id,$i,$t)=split /\t/,$_,4; $t=~s/\\n/\n/g; my $n=substr($s,1)+0; $U[$n]={id=>$id,t=>$t}; push @{$blk{$id}},$n }
my $total=$#U;
my @m; # per sutra: how it was placed
for (split /\n/,slurp("$d/align.tsv")) { s/\r$//; my($s,$l,$o,$p,$e,$sc,$how)=split /\t/; next if $how eq 'U'; $m[substr($s,1)+0]={t=>'Q',l=>$l,o=>$o,p=>$p,e=>$e,sc=>$sc} }
for my $k ('A'..'D') { for (split /\n/,slurp("$d/out-$k.tsv")) { s/\r$//; next unless /\S/; my($s,$t,$ln,$anc,$conf,$note)=split /\t/; my $n=substr($s,1)+0; die "$s already matched\n" if $m[$n];
  my %h=(t=>$t,conf=>$conf,note=>$note//''); if ($t eq 'A') { (my $l=$ln)=~s/^L//; my $o=index($S[$l-1],$anc); die "$s anchor\n" if $o<0; @h{qw(l o)}=($l,$o) } $m[$n]=\%h } }
# manual corrections after review: sutra <TAB> line <TAB> anchor
if (-e "$d/fix.tsv") { for (split /\n/,slurp("$d/fix.tsv")) { s/\r$//; next unless /\S/ && !/^#/; my($s,$ln,$anc)=split /\t/; my $n=substr($s,1)+0;
  if ($ln eq 'P' || $ln eq 'N') { $m[$n]={t=>$ln,conf=>'M',note=>'fixed'}; next } (my $l=$ln)=~s/^L//; my $o=index($S[$l-1],$anc); die "$s fix anchor\n" if $o<0; $m[$n]={t=>'A',l=>$l,o=>$o,conf=>'M',note=>'fixed'} } }
for (1..$total) { die "no placement for S$_\n" unless $m[$_] }
my $SH=qr/[\x{f0d}-\x{f14}]/;
sub bounds { my $x=shift; my @b=(0); while ($x=~/$SH(?:[ \x{a0}\t]*$SH)*[ \x{a0}\t]*/g) { push @b,pos($x) if pos($x)<length($x) } @b }
# start of the sentence that takes the quotation up, including a question or announcement leading into it
sub point { my ($l,$o,$fl,$fo)=@_; my @b=bounds($S[$l-1]); my $i=$#b; $i-- while $i>0 && $b[$i]>$o; my $q=0; $q=1 if substr($S[$l-1],$b[$i],$o-$b[$i])=~/(?:ཞེ་ན|ཅེ་ན|ཤེ་ན|སྙམ་ན)/;
  while ($i>0) { my $prev=substr($S[$l-1],$b[$i-1],$b[$i]-$b[$i-1]);
    my $lead=$prev=~/(?:ཞེ་ན|ཅེ་ན|ཤེ་ན|སྙམ་ན|བྱ་སྟེ|^སྨྲས་པ|^དེའི་ཕྱིར|^དེ་བས་ན)[་ ]*$SH[\x{f0d}-\x{f14} \x{a0}\t]*$/;
    last unless $lead || ($q && $prev=~/དང་[་ ]*$SH[\x{f0d}-\x{f14} \x{a0}\t]*$/);
    last if $l==$fl && $b[$i-1]<$fo; $q=1 if $lead; $i-- }
  return $b[$i] }
# the text between the previous cut and this one is nothing but quoted root words
sub quoteonly { my ($g,$l,$o)=@_; return 0 unless $l>$g->{l} || ($l==$g->{l} && $o>$g->{o}); my $seg;
  if ($l==$g->{l}) { $seg=substr($S[$l-1],$g->{o},$o-$g->{o}) } else { return 0 if grep { !/\S/ } @S[$g->{l}-1..$l-1]; $seg=join("\n",substr($S[$g->{l}-1],$g->{o}),@S[$g->{l}..$l-2],substr($S[$l-1],0,$o)) } return 0 if $seg=~/\x{f0d}\x{f0d}/; return 0 if $seg=~/(?:ཞེས|ཅེས|ཤེས་བྱ|སྨོས|ཞེ་ན)/;
  my @c=$seg=~/([\x{f40}-\x{fbc}\x{f00}]+)/g; return 0 unless @c && @c<80; my @r=map { $U[$_]{t}=~/([\x{f40}-\x{fbc}\x{f00}]+)/g } $g->{a}..$g->{b};
  my @D=(0)x(@r+1); for my $x (@c) { my $diag=0; for my $j (1..@r) { my $old=$D[$j]; $D[$j]= $x eq $r[$j-1] ? $diag+1 : ($D[$j-1]>$old?$D[$j-1]:$old); $diag=$old } } return $D[-1]>=0.8*@c }
# verse quotations: the line above is itself nothing but the preceding root words, so keep the stanza together
sub versecont { my ($n,$line)=@_; return 0 if $line=~/(?:ཞེས|ཅེས|སྨོས|ཞེ་ན|^#)/; my @c=$line=~/([\x{f40}-\x{fbc}\x{f00}]+)/g; return 0 unless @c && @c<20; my %r; $r{$_}=1 for map { $U[$_]{t}=~/([\x{f40}-\x{fbc}\x{f00}]+)/g } grep { $_>0 } $n-4..$n-1; my $k=grep { $r{$_} } @c; return $k>=0.65*@c }
# no lead-in words between the cut and the quotation itself
sub direct { my ($h,$l,$o)=@_; return $h->{l}==$l && substr($S[$l-1],$o,$h->{o}-$o)!~/[\x{f40}-\x{fbc}]/ }
# root chapter of a block id
sub ch { my ($c)=$U[shift]{id}=~/^([^-]+)/; $c }
my @G; my @pend; my ($lastl,$lasto,$laste)=(0,0,0); my ($qel,$qeo)=(0,0);
# end of a quotation as line/offset
my @L0; { my $fm=0; for my $n (1..@S) { my $x=$S[$n-1]; if ($fm<2 && $x=~/^---\s*$/) { $fm++; next } next if $fm==1 || $x=~/^#/; while ($x=~/([\x{f40}-\x{fbc}\x{f00}]+)/g) { push @L0,[$n,pos($x)] } } }
my $prevQ;
for my $n (1..$total) { my $h=$m[$n];
  if ($h->{t} eq 'N') { push @pend,$n; next }
  my $new=0; my ($l,$o);
  if ($h->{t} eq 'P') { die "P with nothing before at S$n\n" unless @G || @pend }
  else {
    if ($h->{t} eq 'Q' && $prevQ && $h->{p}-$prevQ->{e}<=2 && !@pend && ch($n)eq ch($n-1) && !grep { !/\S/ } @S[$prevQ->{l}-1..$h->{l}-1]) { } # one continuous quotation
    else { $l=$h->{l}; $o=point($l,$h->{o},$qel,$qeo);
      # the sentence also holds the earlier quotation: keep them together
      $new=1 unless @G && ($l<$G[-1]{l} || ($l==$G[-1]{l} && $o<=$G[-1]{o}) || $l<$qel || ($l==$qel && $o<$qeo)) } }
      $new=0 if $new && @G && direct($h,$l,$o) && quoteonly($G[-1],$l,$o);
      $new=0 if $new && @G && direct($h,$l,$o) && $o==0 && $l>1 && $S[$l-2]=~/\S/ && versecont($n,$S[$l-2]);
  if ($h->{t} eq 'Q') { $prevQ=$h; my $last=$L0[$h->{e}-1]; ($qel,$qeo)=@$last } elsif ($h->{t} eq 'A') { $prevQ=undef; ($qel,$qeo)=($h->{l},$h->{o}) }
  if ($new) { push @G,{a=>(@pend?$pend[0]:$n),b=>$n,l=>$l,o=>$o,q=>$h}; @pend=() }
  else { if (!@G) { push @G,{a=>(@pend?$pend[0]:$n),b=>$n,l=>($l//$h->{l}),o=>($o//0),q=>$h} } else { $G[-1]{b}=$n } @pend=() } }
if (@pend) { $G[-1]{b}=$pend[-1] }
# checks on the places
my $next=1; my ($pl,$po)=(0,-1);
for my $g (@G) { die "sequence at S$g->{a}\n" unless $g->{a}==$next; $next=$g->{b}+1;
  die "order at S$g->{a}\n" if $g->{l}<$pl || ($g->{l}==$pl && $g->{o}<=$po); ($pl,$po)=($g->{l},$g->{o});
  die "cut without shad at S$g->{a}\n" if $g->{o}>0 && substr($S[$g->{l}-1],0,$g->{o})!~/$SH[\x{f0d}-\x{f14} \x{a0}\t]*$/ }
die "coverage ".($next-1)."\n" unless $next==$total+1;
my ($base)=$csrc=~m{([^/]+)\.md$}; my $dir="0-INBOX/$base";
my $splitrel="$dir/འདུལ་བ་མདོ་རྩ་བ། རང་འགྲེལ་དང་བསྟུན་པའི་དུམ་བུ།.md";
sub suffix { my $n=shift; $n<26 ? chr(97+$n) : chr(97+int($n/26)-1).chr(97+$n%26) }
my (%ins,@split,%cnt); my ($whole,$part)=(0,0); my @placed;
for my $g (@G) { my @links; my $n=$g->{a};
  while ($n<=$g->{b}) { my $id=$U[$n]{id}; my @b=@{$blk{$id}}; my $end=$b[-1]<$g->{b} ? $b[-1] : $g->{b};
    if ($n==$b[0] && $end==$b[-1]) { push @links,"![[$rsrc#^$id]]"; $whole++; push @placed,[$id,$n,$end,$g] }
    else { my $sid=$id.suffix($cnt{$id}++); my $t=join('',map { $U[$_]{t} } $n..$end); $t=~s/[\s\x{a0}]+$//; push @split,[$sid,$t,$id]; push @links,"![[$splitrel#^$sid]]"; $part++; push @placed,[$sid,$n,$end,$g] }
    $n=$end+1 }
  $ins{$g->{l}}{$g->{o}}=\@links }
my %join; $join{$_->[2]}.=$_->[1]."\x01" for @split;
for my $id (keys %join) { my $orig=join('',map { $U[$_]{t} } @{$blk{$id}}); my $got=$join{$id}; s/[\s\x{a0}\x01]+//g for $orig,$got; die "split text differs $id\n" unless $orig eq $got }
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
(my $x=$text)=~s/^!\[\[.*\]\]$//mg; my $y=join("\n",@S); s/[\s\x{a0}]+//g for $x,$y; die "commentary text changed\n" unless $x eq $y;
sub put { my ($f,$s)=@_; my $p=enc($f); die "exists $f\n" if -e $p && !$ENV{OVER}; open my $o,'>:raw',$p or die "$f $!"; utf8::encode($s); print $o $s }
my $sp="---\ntitle: \"འདུལ་བ་མདོ་རྩ་བ། རང་འགྲེལ་དང་བསྟུན་པའི་དུམ་བུ།\"\nsource_file: \"$rsrc\"\nstatus: draft\n---\n\n".join("\n\n",map { "$_->[1] ^$_->[0]" } @split)."\n";
if ($ENV{DRY}) { print "dry run\n" } else { put("$dir/$base-transcluded.md",$text); put($splitrel,$sp) }
open my $p,'>:utf8',"$d/placed.tsv" or die; print $p join("\t",$_->[0],sprintf('S%04d-S%04d',$_->[1],$_->[2]),"L$_->[3]{l}",$_->[3]{o}),"\n" for @placed;
open $p,'>:utf8',"$d/groups.tsv" or die; print $p join("\t",sprintf('S%04d',$_->{a}),sprintf('S%04d',$_->{b}),$_->{l},$_->{o}),"\n" for @G;
open $p,'>:utf8',"$d/warn.txt" or die; print $p "$_\n" for @warn;
print "places ",scalar(@G),", embeds ",$whole+$part," (whole blocks $whole, parts $part), split blocks ",scalar(keys %cnt),", line-start warnings ",scalar(@warn),"\n";
my %sz; for (@G) { my $k=$_->{b}-$_->{a}+1; $sz{$k==1?'1':$k<=3?'2-3':$k<=8?'4-8':$k<=20?'9-20':'21+'}++ } print "group sizes: ",join(' ',map {"$_=$sz{$_}"} sort keys %sz),"\n";
my @big=sort { ($b->{b}-$b->{a}) <=> ($a->{b}-$a->{a}) } @G; print "largest groups: ",join(', ',map { sprintf('%d sutras at L%d (S%04d)',$_->{b}-$_->{a}+1,$_->{l},$_->{a}) } @big[0..7]),"\n";
