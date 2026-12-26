use strict; use warnings; use utf8; binmode STDERR,':utf8'; binmode STDOUT,':utf8';
my ($F)=glob('1-SOURCES/Text/*.md');
my $W='0-INBOX/temp/BID-vinaya';
sub slurp { open my $h,'<:raw',$_[0] or die "$_[0]: $!"; local $/; my $s=<$h>; utf8::decode($s); $s }
my $src=slurp($F);
$src=~s{## གཅི་བའི་བ\nསྐྱབ་བྱ།}{## གཅི་བའི་བསྐྱབ་བྱ།}; die "source changed since backup\n" unless $src eq slurp("$W/before.md");
my @L=split /\n/,$src,-1;
# new base headings, keyed by the first body line of each base (line number + opening words)
my %add=(
 1924=>['སྨན་བསྟེན་པར','སྨན་གྱི་གཞི།'],
 2062=>['ཆོ་ག་ལས་འདས','ལས་ཀྱི་གཞི།'],
 2120=>['གཞི་མ་ཞི་བར','ཕྱིར་བཅོས་པའི་གཞི།'],
 2158=>['འདི་ལ་དགེ་འདུན་ལྷག་མ','དུས་དང་དུས་མ་ཡིན་པ་བསྡུས་པ་འབྱུང་བའི་གཞི།'],
 2200=>['མ་གྲགས་པ','ཡོངས་སུ་སྦྱང་བའི་གཞི།'],
 2214=>['དགེ་འདུན་ཐ་དད་པ','ལས་བྱེ་བའི་གཞི།'],
 2284=>['སོ་སོར་ཐར་པའི་སྡོམ་པས','གནས་མལ་གྱི་གཞི།'],
);
my @out; my ($sec,$n,$zone)=(0,0,0); my %count; my @heads;
for my $i (0..$#L) {
  my $l=$L[$i]; my $ln=$i+1;
  if (my $a=delete $add{$ln}) {
    die "line $ln does not open with expected words\n" unless index($l,$a->[0])==0;
    $sec++; $n=0; push @out,"## $a->[1] ^$sec-0",''; push @heads,"$sec $a->[1]";
  }
  if ($l=~/^## .*\^\d+-0\s*$/) {
    if ($l=~/བསྐྱབ་བྱ/) { $L[$i+1] eq '' or die "no blank after $ln\n"; $L[$i+1]=undef; next }
    (my $t=$l)=~s/^## //; $t=~s/\s*\^\d+-0\s*$//;
    $t='རྩོད་པའི་གཞི།' if $t=~/^འཁྲུག་ལོང/;
    $sec++; $n=0; $zone=1; push @out,"## $t ^$sec-0"; push @heads,"$sec $t"; next;
  }
  next unless defined $l;
  $zone=0 if $l=~/\^a-0\s*$/;
  if ($zone && $l=~/\^(\d+)-(\d+)\s*$/) { $n++; $count{$sec}++; $l=~s/\^\d+-\d+\s*$/^$sec-$n/ }
  if ($l=~/^## མཚན་བྱང་།\s*$/) { $l='## མཚན་བྱང་། ^I-1-0' }
  if ($l=~/^## འགྱུར་ཕྱག\s*$/) { $l='## འགྱུར་ཕྱག ^I-2-0' }
  push @out,$l;
}
die "unused boundaries: @{[keys %add]}\n" if %add;
my $new=join "\n",@out;
# checks: body lines identical (ids aside), every block ends with an id, no duplicate id
my $body=sub { join "\n", map { (my $x=$_)=~s/ ?\^[A-Za-z0-9-]+\s*$//; $x } grep { !/^#+ / && /\S/ } split /\n/,$_[0] };
die "body text differs\n" unless $body->($src) eq $body->($new);
my %seen; while ($new=~/\^([A-Za-z0-9-]+)[ \t]*$/mg) { die "duplicate $1\n" if $seen{$1}++ }
for my $b (split /\n[ \t]*\n/,$new) { $b=~s/\s+$//; next unless $b=~/\S/; next if $b=~/^#+ [^\n]*$/; die "block without id: ",substr($b,0,80),"\n" unless $b=~/\^[A-Za-z0-9-]+$/ }
open my $o,'>:raw',$F or die $!; my $bytes=$new; utf8::encode($bytes); print $o $bytes; close $o;
print "ids: ",scalar(keys %seen),"\n"; print "$_  (1-$count{(split / /,$_)[0]})\n" for @heads;
