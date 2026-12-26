use strict; use warnings; use utf8;
open my $h,'<:utf8','build.pl' or die; local $/; my $b=<$h>; close $h;
my $n=0;
$n+= $b=~s/if \(\$r->\{t\} eq 'START'\) \{/if (\$r->{t} eq 'START' && \$r->{s}!=1417 && \$r->{s}!=1625) {/;
$n+= $b=~s/(push \@nodes,\@keep;)/for (\@keep) { if (\$_->{s}==941) { \$_->{name}='མ་བྱིན་པར་ལེན་པའི་ཕམ་པར་གྱུར་པ'; \$_->{at}=1137 } }\n$1/;
die "patched $n\n" unless $n==2;
open my $w,'>:utf8','build.pl' or die; print $w $b;
