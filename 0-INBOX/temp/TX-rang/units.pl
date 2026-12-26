use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TX-rang';
my ($c)=grep { my $p=$_; utf8::decode($p); $p=~/རང་གི་རྣམ་པར་བཤད/ } glob('1-SOURCES/Commentaries/*.md');
my ($r)=glob('1-SOURCES/Text/*.md');
# snapshots (raw bytes)
use File::Copy; copy($c,"$d/source-snapshot.md") unless -e "$d/source-snapshot.md"; copy($r,"$d/root-snapshot.md") unless -e "$d/root-snapshot.md";
sub slurp { open my $h,'<:raw',shift or die; local $/; my $x=<$h>; utf8::decode($x); $x }
sub norm { my $s=shift; $s=~tr/\x{f0c}\x{a0}/\x{f0b} /; $s=~s/[^\x{f40}-\x{fbc}\x{f00}]//g; $s }
# root sutras: offsets inside each block, nothing dropped
my (@U,@buf); my $fm=0;
for (split /\n/,slurp("$d/root-snapshot.md")) { s/\r$//; if ($fm<2 && /^---\s*$/) { $fm++; next } next if $fm==1;
  if (/^#/) { @buf=(); next } next unless /\S/;
  if (s/\s*\^([\w-]+)\s*$//) { my $id=$1; my $t=join("\n",@buf,$_); @buf=();
    my @cut=(0); while ($t=~/(?:[\x{f0d}-\x{f14}][\s\x{a0}]*)+|(?:(?<=[\x{f40}\x{f42}\x{f64}])|(?<=[\x{f40}\x{f42}\x{f64}][\x{f72}\x{f74}\x{f7a}\x{f7c}]))[ \x{a0}\n]+/g) { push @cut,pos($t) if pos($t)<length($t) }
    my @s; for my $j (0..$#cut) { my $e=$j<$#cut?$cut[$j+1]:length($t); my $p=substr($t,$cut[$j],$e-$cut[$j]); if (norm($p) eq '' && @s) { $s[-1].=$p } else { push @s,$p } }
    my $i=0; push @U, { id=>$id, i=>++$i, t=>$_ } for @s;
  } else { push @buf,$_ } }
# syllable string of commentary, with map back to line/offset
my @L=split /\n/,slurp("$d/source-snapshot.md"); s/\r$// for @L;
my ($S,@ml,@mo)=('');
for my $n (1..@L) { my $x=$L[$n-1]; while ($x=~/([\x{f40}-\x{fbc}\x{f00}]+)/g) { my $sy=$1; my $at=pos($x)-length($sy); push @ml,$n; push @mo,$at; $S.=$sy.' ' } }
my %idx; { my $p=0; my $i=0; for my $sy (split / /,$S) { $idx{$p}=$i++; $p+=length($sy)+1 } }
open my $o,'>:utf8',"$d/units.tsv" or die; open my $m,'>:utf8',"$d/match.tsv" or die;
my ($n,$q,$one)=(0,0,0); my %hist;
for my $u (@U) { $n++; my $sid=sprintf('S%04d',$n);
  (my $w=$u->{t})=~s/\n/\\n/g; print $o join("\t",$sid,$u->{id},$u->{i},$w),"\n";
  my @sy=$u->{t}=~/([\x{f40}-\x{fbc}\x{f00}]+)/g; next if @sy<3;
  my $key=join(' ',@sy).' '; my @h; my $p=0;
  while (($p=index($S,$key,$p))>=0) { push @h,$idx{$p} if exists $idx{$p}; $p++ ; last if @h>60 }
  next unless @h; $q++; $one++ if @h==1; $hist{ @sy<6?'short':'long' }++;
  print $m join("\t",$sid,scalar(@sy),join(',',map {"$ml[$_]:$mo[$_]"} @h)),"\n" }
print "sutras $n, found verbatim $q, unique $one; @{[%hist]}\n";
