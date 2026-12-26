use strict; use warnings; use utf8; binmode STDOUT,':utf8'; use Encode qw(encode);
my $name="འདུལ་བ་མཐའ་དག་གི་སྙིང་པོའི་དོན་ལེགས་པར་བཤད་པ་རིན་པོ་ཆེའི་ཕྲེང་བ།\x{a0}སྟོད་ཆ།";
die "source missing\n" unless -e encode('UTF-8',"../../../1-SOURCES/Commentaries/$name.md");
my $src="1-SOURCES/Commentaries/$name.md";
my $dir=encode('UTF-8',"../../$name"); mkdir $dir unless -d $dir;
sub out { my ($suffix,$stage,$body)=@_; my $p=encode('UTF-8',"../../$name/$name $suffix.md"); die "exists: $suffix\n" if -e $p;
  open my $w,'>:utf8',$p or die "$!"; print $w "---\nsource_file: \"$src\"\nstage: $stage\ndate: 2026-12-26\nstatus: draft\n---\n\n$body" }
sub slurp { open my $h,'<:utf8',$_[0] or die "$_[0]"; local $/; <$h> }
out('TOC Tree','toc-tree',"## དཀར་ཆག\n\n".slurp('tree.md'));
out('TOC notes','toc-notes',slurp('notes-head.md').slurp('added.md'));
