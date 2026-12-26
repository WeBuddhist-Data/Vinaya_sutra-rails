# Task: place the last unmatched root sutras of the Vinayasutra in its autocommentary (part X = your letter)

Folder: C:/Users/LENOVO/Obside/Vinaya_sutra-rails/0-INBOX/temp/TX-rang/
No python/node on this machine (use Read, grep, perl). NEVER edit anything under 1-SOURCES. Edit nothing except your own file out-X.tsv. Do not open other vaults.

The user wants Obsidian transclusions: each run of root sutras is inserted directly above the place where the commentary takes it up, matched very carefully to the MEANING of the commentary's words. The commentary is never cut where there is no shad.

A program has already matched most sutras to the places where the autocommentary quotes them. X-packet.txt lists the sutras it could not match, run by run. Each run shows: PREV (the matched sutra just before), UNPLACED (yours), NEXT (the matched sutra just after), and the commentary text from PREV's quotation to NEXT's quotation ("L<source line>| text"; the marks ⟦PREV⟧ and ⟦NEXT⟧ show where those quotations start; they are not part of the text). Long windows are cut in the middle: open source-snapshot.md at those lines when you need the missing part.

Read your whole packet. For every UNPLACED sutra decide where the commentary takes up its content (it often paraphrases, splits the sutra into pieces, uses a variant wording, or glosses it in other words):
- P : together with PREV (the commentary treats it in the same passage as PREV, or it simply completes PREV's sentence or list, or the commentary never takes it up and it belongs with PREV by topic)
- N : together with NEXT (it opens the topic or sentence NEXT belongs to, or is treated in the passage that leads into NEXT)
- A : at its own place between them. Then give line and anchor: the text where the commentary starts taking it up. It must be at the start of a source line or immediately after a shad (། ༎ ༑), and lie between PREV's and NEXT's quotations.
Order never goes backwards: within a run all P come first, then A rows in text order, then N.

## Output: out-X.tsv (UTF-8, tab separated, no header), one row per UNPLACED sutra, in order
S#### <TAB> P|N|A <TAB> L<line or -> <TAB> anchor or - <TAB> confidence H/M/L <TAB> short note
anchor = 15 to 60 characters copied EXACTLY from that source line (without ⟦⟧ marks), the text that will FOLLOW the inserted root; it must occur only once in the line.

Then run (in the folder): perl check.pl X   and fix until errors 0.

Final reply (short): counts of P/N/A and H/M/L, the doubtful ones (sutra id, why, at most 12), places where you noticed that PREV or NEXT itself seems wrongly matched (important: give ids and lines), and whether you read the whole packet.
