use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TOC-dgongs-rgyan';
my @N;
for my $c (1..8) { open my $h,'<:utf8',"$d/parts/c$c.tsv" or die "c$c missing\n";
  while (<$h>) { s/[\r\n]+$//; next unless /\S/; my @f=split /\t/; die "c$c bad row: $_\n" unless @f==7;
    push @N,{ln=>$f[0],cue=>$f[1],k=>$f[2],title=>$f[3],enum=>$f[4],au=>$f[5],cnt=>$f[6],c=>$c} } }
# fixes made after review: fix.tsv = line, k, field(k|enum|title|drop), value
if (open my $h,'<:utf8',"$d/fix.tsv") { while (<$h>) { s/[\r\n]+$//; next unless /\S/ && !/^#/; my($ln,$k,$f,$v)=split /\t/;
  my @m=grep { $_->{ln}==$ln && $_->{k}==$k } @N; die "fix not matched: $_\n" unless @m;
  if ($f eq 'drop') { $_->{dead}=1 for $m[0] } elsif ($f eq 'add') { die } else { $m[0]{$f}=$v } } @N=grep { !$_->{dead} } @N }
# stack of open enumerations
my @st; my (@orphan,@out);
for my $n (@N) {
  my $ok=0;
  if ($n->{k}>1) {
    for my $i (reverse 0..$#st) { if ($n->{enum} ne '?' && $st[$i]{enum} eq $n->{enum} && $st[$i]{last}<$n->{k}) { $#st=$i; $ok=1; last } }
    if (!$ok) { for my $i (reverse 0..$#st) { if ($st[$i]{last}==$n->{k}-1) { $#st=$i; $ok=2; last } } }
    push @orphan,$n unless $ok;
  }
  if ($ok) { my $L=$st[-1]; $n->{gap}="$L->{last}->$n->{k}" if $n->{k}!=$L->{last}+1; $n->{how}=$ok; $L->{last}=$n->{k} }
  else { push @st,{enum=>$n->{enum},last=>$n->{k}}; $n->{how}=$n->{k}>1?0:1 }
  $n->{depth}=@st; my $L=$st[-1]; push @{$L->{m}},$n;
}
# number by depth
my @num; for my $n (@N) { my $dp=$n->{depth}; if (@num>=$dp) { $#num=$dp-1; $num[-1]++ } else { push @num,1 while @num<$dp } $n->{id}=join '.',@num }
open my $o,'>:utf8',"$d/assembled.tsv" or die;
print $o join("\t",@$_{qw(id title ln cue au k enum cnt c)}),"\n" for @N;
print "nodes ",scalar(@N),"  orphans ",scalar(@orphan),"\n";
for my $n (@N) { print "ORPHAN c$n->{c} L$n->{ln} k=$n->{k} enum=$n->{enum} $n->{title}\n" if $n->{how}==0;
  print "GAP c$n->{c} L$n->{ln} $n->{gap} enum=$n->{enum} $n->{id} $n->{title}\n" if $n->{gap};
  print "BY-ORDER c$n->{c} L$n->{ln} k=$n->{k} enum=$n->{enum} $n->{id} $n->{title}\n" if ($n->{how}//1)==2 && $n->{enum} ne '?' }
# sibling groups against announced count
my %g; for my $n (@N) { (my $p=$n->{id})=~s/\.?\d+$//; push @{$g{$p}},$n }
for my $p (sort { $g{$a}[0]{ln}<=>$g{$b}[0]{ln} } keys %g) { my @s=@{$g{$p}}; my %c; $c{$_->{cnt}}++ for grep { $_->{cnt}=~/^\d+$/ } @s; next unless %c;
  my ($cnt)=sort { $c{$b}<=>$c{$a} } keys %c; print "COUNT under $p (L$s[0]{ln} c$s[0]{c}) announced $cnt found ",scalar(@s),"\n" if $cnt!=@s }
my %dp; $dp{$_->{depth}}++ for @N; print "depth: ",join(' ',map {"$_:$dp{$_}"} sort {$a<=>$b} keys %dp),"\n";
