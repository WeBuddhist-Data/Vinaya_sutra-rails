use strict; use warnings; use utf8; binmode STDOUT,':utf8'; use Encode qw(decode);
open my $h,'<:utf8','source-snapshot.md'; my @L=<$h>;
for (@ARGV) { my ($l,$re)=split /:/,decode('UTF-8',$_),2; print "== $l $re\n"; my $c=0;
  for my $i (($l-40>0?$l-40:0)..($l+40<$#L?$l+40:$#L)) { next if $L[$i]=~/^#/; (my $t=$L[$i])=~tr/\x{f0c}/\x{f0b}/; while($t=~/(.{0,50})($re)(.{0,40})/g){ print "L",$i+1,": $1«$2»$3\n"; last if ++$c>=3 } last if $c>=3 } }
