use strict; use warnings; use utf8; binmode STDOUT,':utf8'; use Encode qw(encode);
my $name='འདུལ་བའི་མདོའི་འགྲེལ་པ་མངོན་པར་བརྗོད་པ་རང་གི་རྣམ་པར་བཤད་པ།';
my $src="1-SOURCES/Commentaries/$name.md";
my $dir=encode('UTF-8',"../../$name"); mkdir $dir unless -d $dir;
sub out { my ($suffix,$stage,$body)=@_; my $p=encode('UTF-8',"../../$name/$name $suffix.md"); die "exists: $suffix\n" if -e $p;
  open my $w,'>:utf8',$p or die "$!"; print $w "---\nsource_file: \"$src\"\nstage: $stage\ndate: 2026-12-25\nstatus: draft\n---\n\n$body" }
open my $h,'<:utf8','tree.md' or die; local $/; my $tree=<$h>; close $h;
out('TOC Tree','toc-tree',"## དཀར་ཆག\n\n$tree");
open $h,'<:utf8','notes-body.md' or die; my $notes=<$h>; close $h;
out('TOC notes','toc-notes',$notes);
