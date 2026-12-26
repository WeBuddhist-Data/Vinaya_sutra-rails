# Task: second check of uncertain root-sutra placements (part X = your letter)

Folder: C:/Users/LENOVO/Obside/Vinaya_sutra-rails/0-INBOX/temp/TX-rang/
No python/node on this machine (use Read, grep, perl). NEVER edit anything under 1-SOURCES. Edit nothing except your own file rev-X.tsv. Do not open other vaults.

Root sutras of the Vinayasutra are being transcluded into its autocommentary: each sutra is inserted above the sentence of the commentary that takes it up. A program matched sutras to quotations; some matches are uncertain (approximate or very short wording, e.g. "མ་ཡིན་ནོ།", which occurs many times). Your job: check them by the MEANING and sequence of the commentary.

X-check.txt lists the sutras to verify. Each block shows the CHECK sutra with the two sutras before and after it (their root order, and the source line where each is placed now; "reliable" marks a trustworthy one), and "AT": the commentary text around the place where the CHECK sutra is matched now (⟦ marks the start of the matched words). When the context is not enough to judge, or the place looks wrong, open source-snapshot.md around the lines of the reliable neighbours (lines can be very long; use perl substr/index to view parts).

For each CHECK sutra: is the matched place really where the commentary takes this sutra up (same topic, right order)? A difference of a few words inside the same sentence does not matter, because the root is inserted before the whole sentence. Report ONLY those that are in a clearly wrong sentence or quotation.

## Output: rev-X.tsv (UTF-8, tab separated, no header), only for wrong ones, in sutra order
S#### <TAB> L<line> <TAB> anchor <TAB> confidence H/M/L <TAB> short note
anchor = 15 to 60 characters copied EXACTLY from that source line, the text where the commentary starts taking the sutra up; it must be at the start of the line or right after a shad (། ༎ ༑), occur only once in the line, and keep root order (not before the previous sutra's place, not after the next one's; if neighbours are wrong too, list them as well).
If nothing is wrong, write an empty file.

Read your whole file. Final reply (short): how many checked, how many wrong, anything important you noticed, and whether you read the whole file.
