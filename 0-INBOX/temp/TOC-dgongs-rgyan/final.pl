use strict; use warnings; use utf8; binmode STDOUT,':utf8';
my $name='བསྟན་བཅོས་འདུལ་བ་མདོ་རྩ་བའི་སྤྱི་དོན་ཊཱིཀ་ཆེན་རིན་ཆེན་ཕྲེང་བའི་དགོངས་རྒྱན།';
my $p="0-INBOX/$name/$name TOC Tree.md"; utf8::encode($p); open my $h,'<:utf8',$p or die;
my ($n,$bad,$dup,$orph)=(0,0,0,0); my %id;
while (<$h>) { chomp; next unless /^ *\* /; $n++; /^( *)\* ([\d.]+?)\.? (.+)$/ or do { $bad++; next }; my($sp,$id,$t)=($1,$2,$3);
  $dup++ if $id{$id}++; (my $par=$id)=~s/\.?\d+$//; $orph++ if length $par && !$id{$par};
  $bad++ unless length($sp)==3*($id=~tr/.//) && $t=~/(།|[གཀཤ][ིེོུ]?)$/ && $t!~/ང།$/ }
print "entries $n  bad $bad  duplicate-ids $dup  missing-parent $orph\n";
