use strict; use warnings; use utf8;
sub slurp { open my $h,'<:utf8',shift or die; local $/; <$h> }
sub spit { open my $w,'>:utf8',shift or die; print $w @_ }
my $b=slurp('build.pl');
my $n=0;
$n+= $b=~s/for \(\@rows\) \{ \$_->\{lv\}=3 if \$_->\{s\}==1767 \|\| \$_->\{s\}==1803 \}/for (\@rows) { \$_->{lv}=3 if \$_->{s}==1767 || \$_->{s}==1803; \$_->{lv}=4 if \$_->{s}==3091 || \$_->{s}==3165 }/;
$n+= $b=~s/next if (\$j<=\$#rows && \$rows\[\$j\]\{t\} eq 'END' && \$rows\[\$j\]\{lv\}==\$r->\{lv\} && \$rows\[\$j\]\{s\}-\$r->\{s\}<=)60 \} push \@keep,\$r \}/if ($1 400) { push \@keep,{%\$r, t=>'BREAK'}; next } } push \@keep,\$r }/;
$n+= $b=~s/(my \$p=\$open\[-1\];\n)/$1  next if !\$n->{c} && \$n->{t} eq 'BREAK';\n/;
$n+= $b=~s/\$n->\{e\}=\$n->\{s\}\+200;/\$n->{e}=\$p->{e};/;
die "patched $n\n" unless $n==4;
spit('build.pl',$b);
my $c=slurp('containers.txt');
$c.="4|3091|3074|3165|སྲོག་ཆགས་དང་བཅས་པའི་ཆུ་ལ་ལོངས་སྤྱོད་པ\n4|4349|4349|4352|སོ་སོར་བཤགས་པར་བྱ་བ་གཞན་དགུ་པོ\n";
spit('containers.txt',$c);
