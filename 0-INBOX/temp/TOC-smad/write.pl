use strict; use warnings; use utf8; binmode STDOUT,':utf8'; use Encode qw(encode decode);
my @f=grep{ decode('UTF-8',$_)=~/སྨད་ཆ/ } glob('../../../1-SOURCES/Commentaries/*.md'); die "source: ",scalar @f unless @f==1;
(my $name=decode('UTF-8',$f[0]))=~s{.*/}{}; $name=~s/\.md$//;
my $src="1-SOURCES/Commentaries/$name.md";
my $dir=encode('UTF-8',"../../$name"); mkdir $dir unless -d $dir;
sub out { my ($suffix,$stage,$body)=@_; my $p=encode('UTF-8',"../../$name/$name $suffix.md"); die "exists: $suffix\n" if -e $p;
  open my $w,'>:utf8',$p or die "$!"; print $w "---\nsource_file: \"$src\"\nstage: $stage\ndate: 2026-12-26\nstatus: draft\n---\n\n$body"; print "$p\n" =~ s///r if 0 }
sub slurp { open my $h,'<:utf8',$_[0] or die "$_[0]"; local $/; <$h> }
out('TOC Tree','toc-tree',"## དཀར་ཆག\n\n".slurp('tree.md'));
out('TOC notes','toc-notes',slurp('notes-head.md').slurp('added.md'));
