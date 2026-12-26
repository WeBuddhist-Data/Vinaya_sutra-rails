# Task: record the sa bcad (the author's OWN announced divisions) of one chunk of a long Tibetan commentary

Vault: C:/Users/LENOVO/Obside/Vinaya_sutra-rails  (cd there; paths below are relative to it)
Work dir: 0-INBOX/temp/TOC-dgongs-rgyan/   There is NO python; use perl/grep and the Read/Write tools.
Text: a commentary on Gunaprabha's Vinayasutra (འདུལ་བ་མདོ་རྩ་བའི་སྤྱི་དོན་ཊཱིཀ་ཆེན, upper volume). Never edit anything under 1-SOURCES.
Your input: read/cK.txt (K = your chunk). Every line is "N| text" (N = source line number); "N+ text" continues the same source line.
read/earlier-cK.tsv lists the division announcements that occur BEFORE your chunk (column 1 = line.clause), so that you can recognise
parts of enumerations that were announced earlier. To see an earlier sentence in full: perl -CSD -ne 'print if $.==123' 0-INBOX/temp/TOC-dgongs-rgyan/source-snapshot.md
Read ALL of your read/cK.txt, in order, in portions (Read with offset/limit; if a portion is too large, take a smaller one). Do not skim,
sample or grep your way through. Base everything on the words of this text only: NO outside knowledge of other outlines, NO invented divisions.

## How the author announces divisions
Often inline, several in one sentence: "X ལ་གཉིས། A་དང་། B་འོ། །" or "...A། B། C་དང་གསུམ་ལས། དང་པོ་ནི།"; later parts open with
"གཉིས་པ་ནི།", "གཉིས་པ་B་ལ་གསུམ།", "གསུམ་པ་...". Note "སྔར་ལྟར་གསུམ་ལས" (the same three parts as before) - those are real divisions too, their names are
those of the earlier list. Which level a "གཉིས་པ་" belongs to is decided by the enumeration, not by proximity. Parts may open many pages later.
NOT divisions: numbered doctrinal lists that are only content, quotations, root words, objections and answers, positions of other schools -
unless the author actually uses them as section frames by opening each part with its ordinal and treating it.

## Output  parts/cK.tsv — one row per part, in the order the parts OPEN in the text, seven TAB-separated fields
   N <TAB> cue <TAB> k <TAB> title <TAB> enum <TAB> A|U <TAB> count
- N     = source line where this part's own explanation opens.
- cue   = exact snippet (8-40 characters) copied from line N at the point of opening (normally starting at the ordinal). Must occur on line N.
- k     = its number within its enumeration (1, 2, 3 ...).
- title = ordinal + the part's name copied VERBATIM (a contiguous string of the source): prefer the wording where the section opens
          (without the final ནི / ལ་གསུམ), else the wording in the enumeration. Never paraphrase or correct spelling. If it opens only as
          "དང་པོ་ནི།", take the name from the enumeration and write ordinal + that name. End with a shad: after ང write "ང་།";
          after ག ཀ ཤ (incl. with vowel) write nothing; otherwise "།".  If never named at all: ordinal + [གཞུང་ནང་མཚན་མི་འདུག] and U.
- enum  = source line of the sentence that ENUMERATED this part and its siblings (the same number for all siblings), or ? if you cannot find it.
- count = how many parts that enumeration announces, or ? if it gives none.
If two parts open on the same line, keep their order within the line. A parent therefore comes before its children.
Divisions announced in your chunk whose parts open AFTER your chunk need no rows; the next reader records them. Parts that open in your chunk
but were enumerated earlier DO need rows. Write the file progressively (append after every few portions) so nothing is lost.

Also write parts/cK-notes.md: enumerations where the announced count differs from the parts found, parts announced but never opened in your
chunk (say which line enumerated them), and anything doubtful.

## Before finishing
Run  perl 0-INBOX/temp/TOC-dgongs-rgyan/check.pl cK  and fix until "errors 0"; look at every "title not verbatim" warning.
Then do a completeness pass: list each place in your chunk with ལ་གཉིས / ལ་གསུམ / ལ་བཞི / ལ་ལྔ / དང་པོ (perl on your read file) and make sure every
real division has all its parts recorded. Reply ONLY with: row count, errors, warnings, and the doubtful points in a few lines.
