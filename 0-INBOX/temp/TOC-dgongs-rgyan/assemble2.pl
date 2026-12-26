use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='.';
sub norm { my $s=shift; $s=~s/\x{0F0C}/་/g; $s=~s/\x{A0}/ /g; $s }
open my $h,'<:utf8',"source-snapshot.md" or die; my @L=map { s/[\r\n]+$//; norm($_) } <$h>;
my @N;
for my $c (1..8) { open my $p,'<:utf8',"parts/c$c.tsv" or die; while (<$p>) { s/[\r\n]+$//; next unless /\S/; my @f=split /\t/;
  push @N,{ln=>$f[0],cue=>norm($f[1]),k=>$f[2],title=>$f[3],enum=>$f[4],au=>$f[5],cnt=>$f[6],c=>$c} } }
my ($pl,$pp)=(0,0);
for my $n (@N) { my $i=index($L[$n->{ln}-1],$n->{cue}); $i = ($n->{ln}==$pl ? $pp : 0) if $i<0; $n->{pos}=$i; ($pl,$pp)=($n->{ln},$i) }
open $h,'<:utf8',"fix.tsv" or die; while (<$h>) { s/[\r\n]+$//; next unless /\S/; my($ln,$k,$f,$v,$tm)=split /\t/; utf8::decode($tm) if defined $tm && !utf8::is_utf8($tm);
  my @m=grep { !$_->{dead} && $_->{ln}==$ln && $_->{k}==$k && (!defined $tm || index($_->{title},$tm)>=0) } @N; die "fix not matched: $_\n" unless @m; if ($f eq 'drop') { $m[0]{dead}=1 } elsif ($f eq "move") { my($tl,$tk)=split /:/,$v; @N=grep { $_!=$m[0] } @N; my($j)=grep { $N[$_]{ln}==$tl && $N[$_]{k}==$tk } 0..$#N; splice @N,$j+1,0,$m[0]; $m[0]{moved}=1 } else { utf8::decode($v) if !utf8::is_utf8($v); $m[0]{$f}=$v } }
@N=grep { !$_->{dead} } @N;
sub span { my($ln,$a,$b,$off)=@_; my $found; for my $try ($ln, $ln-1, $ln+1) { my $l=$L[$try-1]//next; my $i=index($l,$a); next if $i<0; my $j=index($l,$b,$i); next if $j<0;
    my $t=substr($l,$i,$j+length($b)-$i); $t=~s/[་།\s༑༔]+$//; $t = $t=~/ང$/ ? "$t་།" : $t=~/[གཀཤ][ིེོུ]?$/ ? $t : "$t།"; return ($t,$try,$i) } die "span not found $ln $a .. $b\n" }
my @extra;
open $h,'<:utf8',"containers.tsv" or die; while (<$h>) { s/[\r\n]+$//; next unless /\S/; my($ln,$lv,$a,$b)=split /\t/; my($t,$l,$i)=span($ln,norm($a),norm($b));
  push @extra,{ln=>$l,pos=>$i,level=>$lv,title=>$t,au=>'C',ord=>$lv} }
open $h,'<:utf8',"add.tsv" or die; while (<$h>) { s/[\r\n]+$//; next unless /\S/; my($ln,$k,$en,$a,$b)=split /\t/; my($t,$l,$i)=span($ln,norm($a),norm($b));
  push @extra,{ln=>$l,pos=>$i,k=>$k,enum=>$en,title=>$t,au=>'X',cnt=>'?',c=>0,ord=>9} }
push @extra,{ln=>1047,pos=>0,level=>1,title=>"[དཔེ་ཆར་སྐབས་འགོ་ཆད་པ]།",au=>"C",ord=>1,lost=>1};
@extra=sort { $a->{ln}<=>$b->{ln} || $a->{pos}<=>$b->{pos} || $a->{ord}<=>$b->{ord} } @extra;
# passage starts that have a "gzhan lugs" part but no written "rang lugs"
my @Cx=grep { $_->{au} eq "C" && $_->{level}==1 } @extra; my @F;
for my $i (0..$#Cx) { my $s=$Cx[$i]{ln}; my $e=$i<$#Cx ? $Cx[$i+1]{ln} : 10**6;
  my @r=grep { $_->{ln}>=$s && $_->{ln}<$e } @N; if ((grep { $_->{title}=~/གཞན་ལུགས/ } @r) && !grep { $_->{title}=~/རང་ལུགས/ } @r) { push @F,{ln=>$s,pos=>$Cx[$i]{pos},level=>2,title=>"དང་པོ་རང་ལུགས་གཞག་པ།",au=>"C",ord=>5,k=>1,frame=>$Cx[$i]} } }
@extra=sort { $a->{ln}<=>$b->{ln} || $a->{pos}<=>$b->{pos} || $a->{ord}<=>$b->{ord} } @extra,@F; print "frames added at L",join(" ",map $_->{ln},@F),"\n";
my @all; my $xi=0;
for my $n (@N) { while ($xi<@extra && ($extra[$xi]{ln}<$n->{ln} || ($extra[$xi]{ln}==$n->{ln} && $extra[$xi]{pos}<=$n->{pos}))) { push @all,$extra[$xi++] } push @all,$n }
push @all,@extra[$xi..$#extra];
my @ctx; my @st; my $root={id=>'',max=>0,kids=>[]}; my (@rep);
for my $n (@all) {
  my $par;
  if ($n->{au} eq 'C') { $#ctx=$n->{level}-2; $par=@ctx?$ctx[-1]:$root; $n->{seg}=$par->{max}+1; push @ctx,$n; @st=() }
  elsif ($n->{title}=~/གཞན་ལུགས/ && @ctx>1 && $ctx[-1]{frame}) { pop @ctx; $par=$ctx[-1]; $n->{seg}=$n->{k}; @st=({enum=>$n->{enum},par=>$par,last=>$n}) }
  elsif ($n->{child}) { $par=$st[-1]{par}; $n->{seg}=$par->{max}+1 ; $st[-1]{last}=$n }
  elsif ($n->{under}) { my($ul,$ut)=split /:/,$n->{under},2; utf8::decode($ut) if defined $ut && !utf8::is_utf8($ut); my $f; for my $i (reverse 0..$#st) { my $c=$st[$i]{last}; if ($c->{ln}==$ul && (!defined $ut || index($c->{title},$ut)>=0)) { $f=$i; last } } die "under not found $n->{ln}\n" unless defined $f; $#st=$f; $par=$st[$f]{last}; $n->{seg}=$par->{max}+1; push @st,{enum=>$n->{enum},par=>$par,last=>$n} }
  else {
    my $ok=0;
    if ($n->{k}>1) {
      for my $i (reverse 0..$#st) { if ($n->{enum} ne '?' && $st[$i]{enum} eq $n->{enum} && $st[$i]{last}{k}<$n->{k}) { $#st=$i; $ok=1; last } }
      if (!$ok) { for my $i (reverse 0..$#st) { if ($st[$i]{last}{k}==$n->{k}-1) { $#st=$i; $ok=2; last } } }
      push @rep,"ORPHAN L$n->{ln} k=$n->{k} enum=$n->{enum} $n->{title}" if !$ok && @st;
    }
    push @rep,"BYORDER L$n->{ln} k=$n->{k} enum=$n->{enum} after L$st[-1]{last}{ln} e=$st[-1]{enum} $n->{title}" if $ok==2 && $n->{enum} ne "?";
    if ($ok) { $par=$st[-1]{par}; my $p=$st[-1]{last}{k}; push @rep,"GAP L$n->{ln} $p->$n->{k} enum=$n->{enum} $n->{title}" if $n->{k}!=$p+1; $st[-1]{last}=$n }
    else { $par=@st ? $st[-1]{last} : (@ctx?$ctx[-1]:$root); push @st,{enum=>$n->{enum},par=>$par,last=>$n} }
    $n->{seg}=$n->{k};
  }
  push @rep,"DUP L$n->{ln} seg=$n->{seg} under '$par->{id}' $n->{title} (other L".(join ',',map $_->{ln}, grep { $_->{seg}==$n->{seg} } @{$par->{kids}}).")" if grep { $_->{seg}==$n->{seg} } @{$par->{kids}};
  $n->{id}= length($par->{id}) ? "$par->{id}.$n->{seg}" : "$n->{seg}";
  $par->{max}=$n->{seg} if $n->{seg}>$par->{max}; push @{$par->{kids}},$n; $n->{max}=0; $n->{kids}=[]; $n->{parent}=$par;
}
# drop unnamed leaves; unnamed with children keep the ordinal only
my (@omit,@out);
sub walk { my $p=shift; for my $k (@{$p->{kids}}) { if ($k->{title}=~/མི་འདུག/) { if (!@{$k->{kids}}) { push @omit,$k; next } $k->{title}=~s/\s*(?:ནི)?་?\s*\[.*$//; $k->{title}=~s/་+$//; $k->{title}.='།'; $k->{bare}=1 } push @out,$k; walk($k) } }
walk($root);
open my $o,'>:utf8','assembled2.tsv' or die; print $o join("\t",$_->{id},$_->{title},$_->{ln},$_->{au},$_->{k}//'-',$_->{enum}//'-',$_->{cnt}//'-',$_->{bare}?1:0),"\n" for @out;
open $o,'>:utf8','omitted.tsv' or die; print $o join("\t",$_->{parent}{id},$_->{id},$_->{ln},$_->{k}),"\n" for @omit;
open $o,'>:utf8','report.txt' or die; print $o "$_\n" for @rep;
for my $n (@out) { my @s=grep { $_->{au} ne 'C' } @{$n->{kids}}; my %c; $c{$_->{cnt}}++ for grep { ($_->{cnt}//'')=~/^\d+$/ } @s; next unless %c; my ($cnt)=sort { $c{$b}<=>$c{$a} } keys %c;
  print $o "COUNT under $n->{id} L$s[0]{ln} announced $cnt found ",scalar(@s),"\n" if $cnt!=@s }
my %dp; $dp{1+($_->{id}=~tr/.//)}++ for @out; print "nodes ",scalar(@out),"  omitted unnamed ",scalar(@omit),"\ndepth: ",join(' ',map {"$_:$dp{$_}"} sort {$a<=>$b} keys %dp),"\n";
my %r; /^(\S+)/ && $r{$1}++ for @rep; print join(' ',map {"$_ $r{$_}"} keys %r),"\n";
