# Task: place the root text of the Vinayasutra into the great commentary ('Dul ba'i mdo'i rgya cher 'grel pa) (part X = your letter)

Folder: C:/Users/LENOVO/Obside/Vinaya_sutra-rails/0-INBOX/temp/TX-rgya/
No python/node on this machine (use Read, grep, perl). NEVER edit anything under 1-SOURCES. Edit nothing except your own file out-X.tsv (temporary helper files: use your scratchpad). Do not open other vaults.

The user wants Obsidian transclusions: each run of root sutras is inserted directly ABOVE the place where the commentary explains those words (tshig don), matched very carefully to the wording and MEANING of the commentary. The user asked for close attention to the commentary's structure (sa bcad), and that the commentary is never cut where there is no shad. Precision matters more than speed.

## Your files
- X-root.txt : your root sutras in order, "S####<TAB>text"; "## 1-25" lines are the root's block ids.
- X-comm.txt : your stretch of the commentary, "L<source line><TAB>text". Lines whose text starts with # are editorial headings: use them to know where you are; they are NOT insertion points. Marks like ⟦S0123⟧ show where a root sutra is quoted word for word. They are only hints: a quotation may be a later cross-reference, a proof text, or one part of a longer gloss that begins earlier. The marks are not part of the text.
Read the whole of X-comm.txt and X-root.txt (in pages; lines are very long, so use small page limits, or cut long lines into pieces with perl into your scratchpad, if a read is truncated). Do not place anything from word matching alone, and do not guess for parts you did not read.

## How this commentary works
It follows the root sutra by sutra. It usually introduces a sutra with a lead-in (a question "...ཞེ་ན།", or a sentence saying why it is said), quotes the words ("X་ཞེས་བྱ་བ་སྨྲས་ཏེ", "X་ཞེས་བྱ་བ་ལ/ནི", "X་ཞེས་འབྱུང་ངོ"), glosses them, and often adds "འདི་སྐད་བསྟན་ཏེ" (the summary of what is taught), which belongs to the sutra(s) just glossed. One long source line (a paragraph) often treats many sutras one after another.

## How to place
1. Every sutra of your range gets a place, in root order, exactly once. Positions never go backwards in the commentary.
2. One row = one sutra, or a run of consecutive sutras that the commentary takes up together at one place. Each sutra should sit directly above the explanation of its own words: when a paragraph goes on to the next sutra with its own lead-in and gloss, start a new row there (after a shad). Keep together short sutras that are glossed together in one sentence or a short joint passage, or that only together form one statement. Never dump a long run at the top of a paragraph if the commentary takes its parts up one after another.
3. The insertion point is where the discussion of that sutra BEGINS: before its lead-in question or introductory sentence, not between the lead-in and the quoted words, and not after the gloss has started.
4. The insertion point must be at the start of a source line or immediately after a shad (། ༎ ༑ ༔ ༈; after final ག ཀ ཤ the shad is normally omitted and only a space follows). Never inside a sentence or clause. If a discussion begins at the start of a line, use the start of the line.
5. A sutra the commentary never takes up stays with the neighbouring sutras it belongs to by topic.
6. If the commentary takes up root content out of root order, keep root order and say so in the note.
7. Root sutras the commentary only quotes as evidence elsewhere are not moved there.

## Output: out-X.tsv (UTF-8, tab separated, no header), rows in order
first_S <TAB> last_S <TAB> L<source line> <TAB> anchor <TAB> confidence H/M/L <TAB> short note (may be empty)
anchor = 15 to 60 characters copied EXACTLY from that source line (source-snapshot.md, without ⟦⟧ marks): the text that will FOLLOW the inserted root. It must occur only once in the line (make it longer if needed).
H = the commentary clearly explains these words here; M = placed by topic, reasonably sure; L = doubtful.

Write the file in several pieces as you go if it is large. Then run (in the folder): perl check.pl X   and fix until errors 0.

Final reply (short): row count and H/M/L, the doubtful places (sutra ids, line, why, at most 12), any place where the commentary's wording differs from the root in a way that changes the meaning (at most 8), places where the first or last sutra of your range seems to belong to the neighbouring part, and state plainly whether you read the whole of both files.
