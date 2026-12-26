use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my ($f)=grep { my $p=$_; utf8::decode($p); $p=~/རང་གི་རྣམ་པར་བཤད/ } glob('1-SOURCES/Commentaries/*.md');
open my $h,'<:utf8',$f or die; my $n=0;
while(<$h>){ $n++; s/\s+$//; tr/\x{f0c}\x{a0}/\x{f0b} /;
  while (/([^།༎༑༔]{0,90}(?:སྐབས་སོ|སྐབས་སུའོ|(?:དང་པོ|གཉིས་པ|གསུམ་པ|བཞི་པ|ལྔ་པ|དྲུག་པ|བདུན་པ|བརྒྱད་པ|དགུ་པ|བཅུ་པ)འོ(?=[་ །]*།)|(?:ལྟུང་བྱེད|ལྷག་མ|ཕམ་པ)[^།]{0,12}(?:དོ|འོ)(?=[ ]*།)))/g) { print "$n: $1\n" } }
