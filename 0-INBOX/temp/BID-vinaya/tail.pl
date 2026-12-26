use strict; use warnings; use utf8; binmode STDOUT,':utf8'; binmode STDERR,':utf8';
my ($F)=glob('1-SOURCES/Text/*.md');
open my $h,'<:raw',$F or die; local $/; my $s=<$h>; close $h; utf8::decode($s);
($s=~s/^# མཇུག་གི་དོན།[ \t]*$/# མཇུག་གི་དོན། ^a-0/m)==1 or die "tail heading\n";
($s=~s/^### འགྱུར་བྱང།/## འགྱུར་བྱང།/m)==1 or die "colophon heading\n";
my %seen; while ($s=~/\^([A-Za-z0-9-]+)[ \t]*$/mg) { die "duplicate $1\n" if $seen{$1}++ }
my @bad; for my $b (split /\n[ \t]*\n/,$s) { $b=~s/\s+$//; next unless $b=~/\S/; next if $b=~/^#+ [^\n]*$/; push @bad,$b unless $b=~/\^[A-Za-z0-9-]+$/ }
print "blocks without id: ",scalar(@bad),"\n"; print substr($_,0,80),"\n" for @bad;
my ($sec,%n,@seq)=(''); for my $l (split /\n/,$s) { if ($l=~/\^(\d+)-(\d+)\s*$/ && $2>0) { push @seq,"$1-$2" unless $2 == ++$n{$1} } }
print "out of sequence: @{[scalar @seq]}\n", "ids: ",scalar(keys %seen),"\n";
utf8::encode($s); open my $o,'>:raw',$F or die $!; print $o $s; close $o;
