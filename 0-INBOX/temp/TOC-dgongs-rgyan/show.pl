use strict; use warnings; use utf8; binmode STDOUT,':utf8'; my($a,$b)=@ARGV;
open my $h,'<:utf8','assembled2.tsv' or die; while(<$h>){ chomp; my($id,$t,$ln,$au,$k,$e)=split /\t/; next if $ln<$a||$ln>$b; my $dp=($id=~tr/.//); print ".."x($dp>8?8:$dp),"$id L$ln e=$e | ",substr($t,0,45),"\n" }
