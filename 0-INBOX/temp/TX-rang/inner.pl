use strict; use warnings; use utf8; binmode STDOUT,':utf8';
sub lines { open my $h,'<:utf8',shift or die; my @l=<$h>; s/[\r\n]+$// for @l; @l }
my @L=lines('source-snapshot.md'); my %u; for (lines('units.tsv')) { my @f=split /\t/,$_,4; $u{substr($f[0],1)+0}=$f[3] }
my $SH=qr/[\x{f0d}-\x{f14}]/; sub sy { my $t=shift; $t=~s/\\n/ /g; $t=~/([\x{f40}-\x{fbc}\x{f00}]+)/g }
my @c;
for (lines('groups.tsv')) { my ($a,$b,$l,$o)=split /\t/; next unless $o>0; my $before=substr($L[$l-1],0,$o); my $after=substr($L[$l-1],$o,400);
  my ($seg)=$before=~/(?:^|$SH[ \x{a0}]*)([^\x{f0d}-\x{f14}]+$SH[\x{f0d}-\x{f14} \x{a0}]*)$/; next unless defined $seg;
  next if $seg=~/(?:ཞེས|ཅེས|སྨོས|ཤེ་ན|ཞེ་ན|དོ[།༎] ?[།༎]|།།)/;
  my @s=sy($u{substr($a,1)+0}); next if @s<3; my @g=sy($seg); my @af=sy($after); my %A=map {$_=>1} @s;
  my $head="$s[0] $s[1]"; my $gs=join(' ',@g); next unless index(" $gs "," $head ")>=0;
  # the preceding segment must not be the previous root sutra itself
  my @p=sy($u{substr($a,1)-1}//''); my %P=map {$_=>1} @p; my $k=grep { $P{$_} } @g; next if @g && $k>=0.8*@g;
  push @c,[$a,$l,$o,$seg,join(' ',@s[0..($#s<7?$#s:7)]),substr($after,0,60)] }
print scalar(@c)," candidates\n"; for (@c) { print "$_->[0] L$_->[1]\@$_->[2]\n   before: ",substr($_->[3],-90),"\n   after : $_->[5]\n" }
