use strict; use warnings; use utf8; binmode STDOUT,':utf8'; binmode STDERR,':utf8';
my ($F)=glob('1-SOURCES/Text/*.md');
open my $h,'<:raw',$F or die; local $/; my $src=<$h>; close $h; utf8::decode($src);
my @L=split /\n/,$src,-1;
my ($map,%n,@out,%heads,@order)=(0); my ($zone,$sec,$old)=(0,0,0); my $dropped=0;
for (my $i=0;$i<@L;$i++) {
  my $l=$L[$i];
  if ($l=~/^## (.*?)\s*\^(\d+)-0\s*$/) {
    my $t=$1; $zone=1;
    if ($t=~/^དགེ་སློང་(?:གི|མའི)་རྣམ་པར་འབྱེད་པ།/) { die "no blank\n" unless $L[$i+1] eq ''; $i++; $dropped++; next }
    $sec++; $heads{$sec}=$t; push @out,"## $t ^$sec-0"; next;
  }
  $zone=0 if $l=~/\^a-0\s*$/;
  if ($zone && $l=~/\^\d+-\d+\s*$/) { my $k=++$n{$sec}; $l=~s/\^\d+-\d+\s*$/^$sec-$k/ }
  push @out,$l;
}
die "dropped $dropped\n" unless $dropped==2;
my $new=join "\n",@out;
my $body=sub { join "\n", map { (my $x=$_)=~s/ ?\^[A-Za-z0-9-]+\s*$//; $x } grep { !/^#+ / && /\S/ } split /\n/,$_[0] };
die "body text differs\n" unless $body->($src) eq $body->($new);
my %seen; while ($new=~/\^([A-Za-z0-9-]+)[ \t]*$/mg) { die "duplicate $1\n" if $seen{$1}++ }
for my $b (split /\n[ \t]*\n/,$new) { $b=~s/\s+$//; next unless $b=~/\S/; next if $b=~/^#+ [^\n]*$/; die "block without id: $b\n" unless $b=~/\^[A-Za-z0-9-]+$/ }
my $bytes=$new; utf8::encode($bytes); open my $o,'>:raw',$F or die $!; print $o $bytes; close $o;
print "ids ",scalar(keys %seen),", body lines identical\n"; print "$_ $heads{$_} (1-$n{$_})\n" for 1..$sec;
