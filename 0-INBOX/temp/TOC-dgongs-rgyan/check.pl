use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $d='0-INBOX/temp/TOC-dgongs-rgyan'; my $c=shift;
open my $h,'<:utf8',"$d/source-snapshot.md" or die; my @l=<$h>; my $all=join '',@l;
my $norm=sub { my $x=shift; $x=~s/\x{0F0C}/་/g; $x=~s/[\x{200b}\x{a0}\s]+//g; $x };
my $na=$norm->($all);
open $h,'<:utf8',"$d/parts/$c.tsv" or die "no parts/$c.tsv\n"; my ($n,$e,$w,$prev,$pp)=(0,0,0,0,-1);
while (<$h>) { s/[\r\n]+$//; next unless /\S/; $n++; my @f=split /\t/;
  if (@f!=7) { print "row $n: need 7 fields\n"; $e++; next }
  my ($ln,$cue,$k,$title,$enum,$au,$cnt)=@f;
  if ($ln!~/^\d+$/ || $ln<1 || $ln>@l) { print "row $n: bad line\n"; $e++; next }
  my $pos=index($norm->($l[$ln-1]),$norm->($cue)); if ($pos<0) { print "row $n: cue not on line $ln\n"; $e++ }
  if ($ln<$prev) { print "row $n: line order goes backwards\n"; $e++ } $prev=$ln;
  print "row $n: k must be a number\n" and $e++ unless $k=~/^\d+$/;
  print "row $n: enum must be a line number or ?\n" and $e++ unless $enum=~/^(\d+|\?)$/;
  print "row $n: A or U\n" and $e++ unless $au=~/^[AU]$/;
  if ($au eq 'A') { (my $t=$title)=~s/[།\s]+$//; if (index($na,$norm->($t))<0) { print "row $n: warning title not verbatim: $title\n"; $w++ } }
}
print "nodes $n errors $e warnings $w\n";
