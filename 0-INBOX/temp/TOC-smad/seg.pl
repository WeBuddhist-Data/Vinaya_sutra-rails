use strict; use warnings; use utf8; binmode STDOUT,':utf8';
# split the body (headings skipped) into shad-delimited clauses with line numbers
open my $h,'<:utf8','source-snapshot.md' or die; my $n=0; my $fm=0;
while(<$h>){ $n++; s/[\r\n]+$//; next if /^#/; next unless /\S/; s/\s*\^[\w-]+\s*$//; tr/\x{f0c}\x{a0}/\x{f0b} /;
  for my $s (split /[།༎༈༄༅]+/) { $s=~s/^[\s་]+|[\s་]+$//g; next unless length $s; print "$n\t$s\n" } }
