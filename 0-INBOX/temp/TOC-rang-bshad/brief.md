# Task: record the divisions the text itself states in one stretch of the Vinayasutra autocommentary (part K = your number)

Folder: C:/Users/LENOVO/Obside/Vinaya_sutra-rails/0-INBOX/temp/TOC-rang-bshad/
No python/node on this machine (use Read, grep, perl). NEVER edit anything under 1-SOURCES. Edit nothing except your own file cK.tsv. Do not open other vaults.

The user wants a sa bcad TOC tree of this commentary: ONLY the divisions the text itself states, in its own wording. Never invent a heading, never supply a topic name of your own. The "## ... ^N-0" heading lines in the file were added by editors: they are NOT evidence, do not record them.

This is an Indian word commentary; it has no formal sa bcad. Its own structural signals are:
- its opening list of the chapters (gzhi), around source line 22;
- closing statements that name the section just finished ("... རྫོགས་སོ", "... སྐབས་སོ", "... རྣམས་རྫོགས་སོ", and rule-closing titles such as "... པའི་ལྟུང་བྱེད་དོ", "... ལྷག་མའོ", "... སྤང་བའོ / ...པའོ" with an ordinal);
- opening or announcing statements that name what is now taken up;
- an announced list of parts that then GOVERNS the following exposition (the author names N kinds and treats them one after another over a stretch).
Do NOT record lexical glosses or small lists explained inside one paragraph; they are not divisions of the text.

Read the whole of cK.txt ("L<source line><TAB>text"; read in pages). Do not rely on grep for closing formulas alone.

## Output: cK.tsv (UTF-8, tab separated, no header), rows in source order
L<line> <TAB> type <TAB> level <TAB> name <TAB> quote <TAB> short note
- type: END (closing statement of a section), START (opening/announcement of a section), LIST (announcement of a governing list; put the count in the note), ITEM (a member of such a list at the place it is taken up).
- level: 1 = chapter (gzhi); 2 = major part of a chapter (an offence class, a named major subsection); 3 = a single rule or sub-section; 4 and higher = deeper.
- name: the section's name in the text's own words, without the closing particle (e.g. from "བརྫུན་དུ་སྨྲ་བའི་ལྟུང་བྱེད་དོ" the name is "བརྫུན་དུ་སྨྲ་བའི་ལྟུང་བྱེད"). It must be a contiguous substring of the quote.
- quote: 10 to 120 characters copied EXACTLY from that line, containing the name.
If a rule is clearly treated but the text never names it as a section, do not record it; mention it in your report instead.

Then run (in the folder): perl check.pl K   and fix until errors 0.

Final reply (short): rows by type, the doubtful places (line and why, at most 12), places where you saw a rule or section treated without any name, anything odd in the text, and state plainly whether you read the whole file.
