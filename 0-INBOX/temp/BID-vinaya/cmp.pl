use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub load { my($f,$skiph)=@_; open my $h,'<:utf8',$f or die; my $s=''; while(<$h>){ s/\r?\n//; next if $skiph && /^#+\s/; s/\s*\^[A-Za-z0-9-]+\s*$//; s/^#+\s*//; $s.=$_ } $s=~s/[\s\x{FEFF}]//g; $s }
my($a,$b)=(load($ARGV[0],0), load($ARGV[1],1)); 
my $i=0; $i++ while $i<length($a) && $i<length($b) && substr($a,$i,1) eq substr($b,$i,1);
print length($a)," vs ",length($b), $a eq $b ? " identical\n" : " first difference at $i\n  A: ".substr($a,$i>30?$i-30:0,90)."\n  B: ".substr($b,$i>30?$i-30:0,90)."\n";
