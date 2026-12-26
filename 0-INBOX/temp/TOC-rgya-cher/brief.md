# Task: record the divisions the text itself states in one stretch of the Vinayasutra extensive commentary (འདུལ་བའི་མདོའི་རྒྱ་ཆེར་འགྲེལ་པ།) (part K = your number)

Folder: C:/Users/LENOVO/Obside/Vinaya_sutra-rails/0-INBOX/temp/TOC-rgya-cher/
No python/node on this machine (use Read, grep, perl). NEVER edit anything under 1-SOURCES. Edit nothing except your own file cK.tsv. Do not open other vaults or other commentaries.

The user wants a sa bcad TOC tree of this commentary: ONLY the divisions the text itself states, in its own wording. Never invent a heading, never supply a topic name of your own. The "## ... ^N-0" heading lines in the file were added by editors: they are NOT evidence, do not record them.

This is an Indian word commentary; it has no formal sa bcad. Its own structural signals are:
- announcements of what is taken up ("ད་ནི ... བརྗོད་པར་བྱ་སྟེ", "... གི་སྐབས་སོ" at the start of a section);
- closing statements that name the section just finished ("... རྫོགས་སོ", "... སྐབས་སོ", "... སྐབས་ནས་འབྱུང་བ་རྫོགས་སོ", and rule-closing titles such as "... པའི་ལྟུང་བྱེད་དོ", "... དགེ་འདུན་ལྷག་མའོ", "... སྤང་བའོ"). This text usually quotes the sutra's closing words and then restates them with རྫོགས་སོ;
- an announced list of parts that then GOVERNS the following exposition (the author names N kinds and treats them one after another over a stretch).
Do NOT record lexical glosses or small lists explained inside one paragraph; they are not divisions of the text.

Read the whole of cK.txt ("L<source line><TAB>text"; lines are very long; read it all in pieces, e.g. with perl substr, or Read in pages). Do not rely on grep for closing formulas alone: rule endings may lack རྫོགས་སོ.

## Output: cK.tsv (UTF-8, tab separated, no header), rows in source order
L<line> <TAB> type <TAB> level <TAB> name <TAB> quote <TAB> short note
- type: END (closing statement of a section), START (opening/announcement of a section), LIST (announcement of a governing list; put the count in the note), ITEM (a member of such a list at the place it is taken up).
- level: 1 = chapter (gzhi); 2 = major part of a chapter (an offence class such as the pham pa class, lhag ma class, spang ba class, ltung byed class, or a named major subsection of a chapter); 3 = a single rule (one pham pa, one lhag ma, one spang ba, one ltung byed) or a subsection of a chapter; 4 = a part of a rule (its rnam par 'byed pa, phran tshegs, zhu ba, 'dul byed sections); 5 and higher = deeper.
- name: the section's name in the text's own words, without the closing particle and without "ཞེས་བྱ་བ" (e.g. from "བརྫུན་དུ་སྨྲ་བའི་ལྟུང་བྱེད་དོ" the name is "བརྫུན་དུ་སྨྲ་བའི་ལྟུང་བྱེད"). It must be a contiguous substring of the quote. Prefer the fullest form of the name that the text gives (the commentary's restatement rather than the short sutra words).
- quote: 10 to 160 characters copied EXACTLY from that line, containing the name.
One row per section closing: when the same closing is restated two or three times in a row, record it once. When a passage closes two different sections (e.g. 'dul byed section and then the whole rule), record both, inner first.
If a rule is clearly treated but the text never names it as a section, do not record it; mention it in your report instead.

Then run (in the folder): perl check.pl K   and fix until errors 0.

Final reply (short): rows by type, the doubtful places (line and why, at most 12), places where you saw a rule or section treated without any name, anything odd in the text (gaps, repeated or missing passages, where the commentary ends), and state plainly whether you read the whole file.
