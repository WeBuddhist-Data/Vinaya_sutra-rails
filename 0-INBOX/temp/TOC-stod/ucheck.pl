use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $O=join '|',sort{length($b)<=>length($a)} qw(དང་པོ གཉིས་པ གསུམ་པ བཞི་པ ལྔ་པ དྲུག་པ བདུན་པ བརྒྱད་པ དགུ་པ བཅུ་པ);
open my $h,'<:utf8','heads.txt'; my (@n,%kids);
while(<$h>){ chomp; /^L(\d+) (\S+) (.*)$/ or next; my ($l,$id,$t)=($1,$2,$3); (my $p=$id)=~s/-0$//; $t=~s/^($O)(?=་|$)་?//; push @n,[$l,$p,$t]; my @a=split /-/,$p; pop @a; $kids{join '-',@a}++ if @a }
sub syl { my %h; $h{$_}=1 for grep{!/^(?:དང|པ|བ|པའི|བའི|ལ|ཀྱི|གྱི|གི)$/} $_[0]=~/([\x{f40}-\x{fbc}]+)/g; \%h }
open $h,'<:utf8','v-unmatched.tsv';
while(<$h>){ chomp; next if /ཡན་ལག་ལ་|>> གཞི|བསམ་པ་ལ་/; my ($l,$n,$rest)=split /\t/; my ($seg)=split / >> /,$rest; $l=~s/L//;
  (my $subj=$seg)=~s/་ལ་[^་]+(?:་(?:སྟེ|ལས))?$//; $subj=~s/^($O)་//; $subj=~s/^($O)་?//;
  my $s=syl($subj); next unless %$s; my $best; my $bs=0;
  for my $x (@n) { next if $x->[0]>$l+1 || $x->[0]<$l-30; my $t=syl($x->[2]); next unless %$t; my $k=grep{$t->{$_}} keys %$s; my $m=keys %$s>keys %$t?keys %$s:keys %$t; my $sc=$k/$m; if($sc>=$bs){$bs=$sc;$best=$x} }
  if ($bs>=0.7) { print "L$l\t$seg\t=> $best->[1] $best->[2] kids=",($kids{$best->[1]}//0),"\n" } else { print "L$l\t$seg\t=> (no node)\n" } }
