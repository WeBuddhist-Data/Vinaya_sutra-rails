use strict; use warnings; use utf8;
open my $h,'<:utf8','build.pl' or die; local $/; my $x=<$h>; close $h;
# questions: also the ཅེ་ན / ཤེ་ན forms, and a question made of several parts joined by དང་
$x=~s/sub point \{.*?\n  return \$b\[\$i\] \}\n/<<'P'/se or die "point\n";
sub point { my ($l,$o,$fl,$fo)=@_; my @b=bounds($S[$l-1]); my $i=$#b; $i-- while $i>0 && $b[$i]>$o; my $q=0;
  while ($i>0) { my $prev=substr($S[$l-1],$b[$i-1],$b[$i]-$b[$i-1]);
    my $lead=$prev=~/(?:ཞེ་ན|ཅེ་ན|ཤེ་ན|སྙམ་ན|བརྗོད་པར་བྱ་སྟེ|བཤད་པར་བྱ་སྟེ|^སྨྲས་པ|^དེའི་ཕྱིར|^དེ་བས་ན)[་ ]*$SH[\x{f0d}-\x{f14} \x{a0}\t]*$/;
    last unless $lead || ($q && $prev=~/དང་[་ ]*$SH[\x{f0d}-\x{f14} \x{a0}\t]*$/);
    last if $l==$fl && $b[$i-1]<$fo; $q=1 if $lead; $i-- }
  return $b[$i] }
P
# a quoted run is kept together only when the next quotation follows directly and no section end lies between
$x=~s/(sub quoteonly \{.*?)return 0 if \$seg=~/$1return 0 if \$seg=~\/\\x{f0d}\\x{f0d}\/; return 0 if \$seg=~/s or die "qo\n";
$x=~s/\$new=0 if \$new && \@G && quoteonly\(\$G\[-1\],\$l,\$o\);/\$new=0 if \$new && \@G && direct(\$h,\$l,\$o) && quoteonly(\$G[-1],\$l,\$o);/ or die "c1\n";
$x=~s/\$new=0 if \$new && \@G && \$o==0 && \$l>1 &&/\$new=0 if \$new && \@G && direct(\$h,\$l,\$o) && \$o==0 && \$l>1 &&/ or die "c2\n";
$x=~s/(# root chapter of a block id\n)/# no lead-in words between the cut and the quotation itself\nsub direct { my (\$h,\$l,\$o)=\@_; return \$h->{l}==\$l && substr(\$S[\$l-1],\$o,\$h->{o}-\$o)!~\/[\\x{f40}-\\x{fbc}]\/ }\n$1/ or die "c3\n";
open $h,'>:utf8','build.pl' or die; print $h $x;
