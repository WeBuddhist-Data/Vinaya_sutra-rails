use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub slurp { my $p=shift; utf8::encode($p); open my $h,'<:raw',$p or die "open\n"; local $/; my $x=<$h>; utf8::decode($x); $x }
my ($dir)=grep { -d && /རྒྱ་ཆེར/ } map { my $p=$_; utf8::decode($p); $p } glob('0-INBOX/*');
$dir//=do { my ($x)=grep { utf8::decode($_); /རྒྱ་ཆེར/ } glob('0-INBOX/*'); $x };
my $base=(split m{/},$dir)[-1];
my $t=slurp("$dir/$base-transcluded.md"); my %f; my ($n,$bad,$got)=(0,0,'');
while ($t=~/^!\[\[([^#\]]+)#\^([\w-]+)\]\]$/mg) { my($p,$id)=($1,$2); $n++;
  $f{$p}//=do { my %h; my @buf; my $fm=0; for (split /\n/,slurp($p)) { s/\r$//; if ($fm<2 && /^---\s*$/) { $fm++; next } next if $fm==1; if (!/\S/ || /^#/) { @buf=(); next } if (s/\s*\^([\w-]+)\s*$//) { die "duplicate id $1\n" if exists $h{$1}; $h{$1}=join('',@buf,$_); @buf=() } else { push @buf,$_ } } \%h };
  if (defined $f{$p}{$id}) { $got.=$f{$p}{$id} } else { $bad++ } }
# root text from the start, in order, exactly once, up to where this volume stops
my ($r)=map { my $p=$_; utf8::decode($p); $p } glob('1-SOURCES/Text/*.md');
my ($all,@buf)=(''); my $fm=0; for (split /\n/,slurp($r)) { s/\r$//; if ($fm<2 && /^---\s*$/) { $fm++; next } next if $fm==1; if (!/\S/ || /^#/) { @buf=(); next } if (s/\s*\^([\w-]+)\s*$//) { $all.=join('',@buf,$_); @buf=() } else { push @buf,$_ } }
s/[\s\x{a0}]+//g for $all,$got;
print "embeds $n, broken links $bad, root text once and in order (a prefix of the root): ",(index($all,$got)==0?"yes":"NO"),", covers ".length($got)." of ".length($all)." chars\n";
