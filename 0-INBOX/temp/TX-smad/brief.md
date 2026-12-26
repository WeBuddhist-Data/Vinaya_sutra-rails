# Task: place the root text of the Vinayasutra into the commentary "Rin po che'i phreng ba", lower volume (part X = your letter)

Folder: C:/Users/LENOVO/Obside/Vinaya_sutra-rails/0-INBOX/temp/TX-smad/
No python/node on this machine (use Read, grep, perl). NEVER edit anything under 1-SOURCES. Edit nothing except your own file out-X.tsv. Do not open other vaults.

The user wants Obsidian transclusions: each run of root sutras is inserted directly ABOVE the place where the commentary explains those words (tshig don), matched very carefully to the MEANING of the commentary. The user asked for close attention to the commentary's own sa bcad, and that the commentary is never cut where there is no shad. Precision matters more than speed.

## Your files
- X-root.txt : your root sutras in order, "S####<TAB>text"; "## 1-25" lines are the root's block ids.
- X-comm.txt : your stretch of the commentary, "L<source line><TAB>text". Lines whose text starts with # are sa bcad headings (an editorial copy of the author's sa bcad, with numbers in the block id): use them to know where you are; they are NOT insertion points. Marks like ⟦S0123⟧ show where a root sutra is quoted word for word. They are only hints: a quotation may be a cross-reference or a proof text. The marks are not part of the text.
Read the whole of X-comm.txt and X-root.txt (in pages; lines are long, so use small page limits if a read is truncated). Do not place anything from word matching alone, and do not guess for parts you did not read.

## How this commentary works
For many topics it has a general exposition (སྤྱི་དོན) and then an exposition of the root words (གཞུང་དོན), the latter often citing "X་ཞེས་པ" lemmata and glossing them one by one. The root belongs at the གཞུང་དོན / word gloss, not at the སྤྱི་དོན. Where a topic has no separate word gloss, put the run where the commentary takes up that content. Some stretches (the latter chapters) gloss the root very tersely, sutra by sutra, inside long paragraphs: there, keep a paragraph's run together at the start of the line unless the paragraph is long and clearly treats separate groups.

## How to place
1. Every sutra of your range gets a place, in root order, exactly once. Positions never go backwards in the commentary.
2. One row = a run of consecutive sutras that the commentary takes up at one place. Where the commentary works group by group, give each group its own row, so that the root sits directly above its own explanation. Split a run when a new sa bcad node opens inside it or its parts are explained in separate places. But do not fragment: several short sutras glossed together in a few sentences stay as one run. Do not dump a long run at the top of a section if the commentary takes its parts up one after another further down.
3. The insertion point is above the lead-in of the topic (the sa bcad sentence such as "གཉིས་པ་...ནི།", "གཞུང་དོན་ནི།", "... ལ་གཉིས།"), not after it. If a # heading precedes that sentence, the insertion point is that sentence (below the heading).
4. The insertion point must be at the start of a source line or immediately after a shad (། ༎ ༑ ༔ ༈; after final ག ཀ ཤ the shad is normally omitted and only a space follows). Never inside a sentence or clause. Prefer the start of a line; cut inside a line only when the parts before and after clearly explain different sutras.
5. A sutra the commentary never takes up stays with the neighbouring sutras it belongs to by topic.
6. If the commentary takes up root content out of root order, keep root order and say so in the note.
7. Root sutras the commentary only quotes as evidence in another discussion are not moved there.

## Output: out-X.tsv (UTF-8, tab separated, no header), rows in order
first_S <TAB> last_S <TAB> L<source line> <TAB> anchor <TAB> confidence H/M/L <TAB> short note
anchor = 15 to 60 characters copied EXACTLY from that source line (source-snapshot.md, without ⟦⟧ marks): the text that will FOLLOW the inserted root. It must occur only once in the line.
H = the commentary clearly explains these words here; M = placed by topic, reasonably sure; L = doubtful.

Then run (in the folder): perl check.pl X   and fix until errors 0.

Final reply (short): row count and H/M/L, the doubtful places (sutra ids, line, why, at most 12), places where the first or last sutra of your range seems to belong to the neighbouring part, and state plainly whether you read the whole of both files.
