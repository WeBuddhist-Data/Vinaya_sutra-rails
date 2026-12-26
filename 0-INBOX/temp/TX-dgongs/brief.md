# Task: place the root text of the Vinayasutra into the commentary dGongs rgyan (part X = your letter)

Folder: C:/Users/LENOVO/Obside/Vinaya_sutra-rails/0-INBOX/temp/TX-dgongs/
No python/node on this machine (use Read, grep, perl). NEVER edit anything under 1-SOURCES. Edit nothing except your own file out-X.tsv. Do not open other vaults.

The user wants Obsidian transclusions: each run of root sutras is inserted directly ABOVE the place where the commentary takes up that content, matched very carefully to the MEANING of the commentary's words. The user asked for close attention to the commentary's own sa bcad, and that the commentary is never cut where there is no shad.

## Your files
- X-root.txt : your root sutras in order, "S####<TAB>text"; "## 1-25" lines are the root's block ids.
- X-comm.txt : your stretch of the commentary, "L<source line><TAB>text". Marks like ⟦S0123⟧ show where a root sutra is quoted word for word. They are hints only: a quotation may be a cross-reference or a proof text, not the place where that sutra is taken up. The marks are not part of the text.
- X-toc.txt : the commentary's sa bcad entries of your stretch with their source line.
Read the whole of X-comm.txt and X-root.txt (read in pages). Do not guess a placement from word matching alone.

## How to place
1. Every sutra of your range gets a place, in root order, exactly once. Positions never go backwards in the commentary.
2. One row = a run of consecutive sutras that the commentary takes up at one place. Where the commentary works sutra by sutra (or clause group by clause group), give each its own row. Where it treats a whole topic together (spyi don), put the run of that topic above the sentence that opens the topic. Split a run when a new sa bcad node opens inside it or its parts are explained in separate places. Follow the commentary; do not cut finer than it does, and do not dump a long run at the top of a section if the commentary takes its parts up one after another further down.
3. The insertion point is above the lead-in of the topic (the sa bcad announcement such as "གཉིས་པ་...ནི།", "... ཞེས་སོགས་ཀྱི་སྐབས་སུ", "༈ ..."), not after it.
4. The insertion point must be at the start of a source line or immediately after a shad (། ༎ ༑ ༔ ༈; after final ག ཀ ཤ the shad is normally omitted and only a space follows). Never inside a sentence or clause.
5. A sutra the commentary never takes up stays with the neighbouring sutras it belongs to by topic.
6. If the commentary takes up root content out of root order, keep root order and say so in the note.
7. Root sutras the commentary only quotes as evidence in another discussion are not moved there.

## Output: out-X.tsv (UTF-8, tab separated, no header), rows in order
first_S <TAB> last_S <TAB> L<source line> <TAB> anchor <TAB> confidence H/M/L <TAB> short note
anchor = 15 to 60 characters copied EXACTLY from that source line (source-snapshot.md, without ⟦⟧ marks): the text that will FOLLOW the inserted root. It must occur only once in the line.
H = the commentary clearly takes up these words here; M = placed by topic, reasonably sure; L = doubtful.

Then run:  cd to the folder; perl check.pl X   and fix until errors 0.

Final reply (short): row count and H/M/L, the doubtful places (sutra ids, line, why, at most 15), anything odd in the root or commentary text, and state plainly whether you read the whole of both files.
