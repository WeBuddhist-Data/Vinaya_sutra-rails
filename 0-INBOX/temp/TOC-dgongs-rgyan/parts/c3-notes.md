# c3 notes (source lines 1411-2084)

192 rows in c3.tsv. check.pl: errors 0, warnings 117. All warnings come from titles composed as ordinal + name; with the ordinal removed, every name is a contiguous string of the source (the two hits of a scripted re-test, lines 1673 and 2016, are names beginning with འ that the test script itself mis-stripped).

## Frame and enum conventions used (merge step please check)
- Line 28 enumerates the standing frame: two parts (line reads དགག་པ་གཉིས), the first having three parts (གཞུང་སྔ་ཕྱིའི་འབྲེལ, འབྲེལ་པ་ཅན་གྱི་གཞུང་དོན་སྤྱིར་བསྟན་པ, དོན་སྦྱོར་བ་བྱེ་བྲག་ཏུ་བཤད་པ = ངག་དོན).
- The first root-level part (own position) is never opened by name in this chunk, so it has no row. The gzhan lugs rows (1489, 1707, 1865; enum 28, count 2) are its sibling, at root level. The འབྲེལ་པ་ཅན and ངག་དོན rows of the same section belong one level below that unnamed part.
- Its first child (གཞུང་སྔ་ཕྱིའི་འབྲེལ, covered by quoting the root words) never opens either.
- For འབྲེལ་པ / ངག་དོན, enum = the line of that section's སྔར་ལྟར་ལས (1409, 1505, 1771), not line 28.

## Counts that differ / ordinal or wording faults in the source
- 1423: the third of four (ཚུལ་ཇི་ལྟར་སྐྱོང་བ) reads གཉིས་པ་ནི. Recorded k=3 with title ordinal གསུམ་པ.
- 1505: སྔར་ལྟར་གཉིས་ལས, but a third part ངག་དོན opens at 1705 (row k=3, count 2).
- 1561: བཅུ་གཉིས་པོ (kept).
- 1771: "དྲུག་ཡོད" after a list whose first member is འབྲེལ་བ་ཅན་གྱི་གཞུང་དོན་སྤྱིར་བསྟན་པ. Read as: that member is the section's second part (row without an ordinal in the source), and the other six are its children.
- 1849: ཀྱད་པར (sic).
- 1911: ལང་པ་ནི stands for ལྔ་པ (cue kept as written, title ordinal ལྔ་པ).
- 2016: འབུལ་བ྄་ contains a stray mark, kept. The split of the five (གཞི / འབུལ་བ་མཐུན་ཕྱོགས་ཁས་བླངས་པ) is judged from the root words quoted for items 4 and 5.

## Announced but not opened in this chunk
- Enumerated at 2064: ངག་དོན; spyi don parts 2 (རྟེན་གྱི་ཡན་ལག་བཤད་པ) and 3 (བསྡུས་དོན་བཤད་པ); parts 3-8 of the eight (ངོ་བོ, མཚན་ཉིད, རྒྱུ, གྲངས་ངེས, གོ་རིམ, སྒྲ་བཤད་པ).
- Enumerated at 2080: part 2 of བསྡུ་བ (the བཅས་རང་གི་ཁྱད་པར་ལ་དཔྱད་པ).

## Doubtful inclusions (author gives ordinals, but the material is slight)
- 1653-1657: five kinds of ལྕི་ཡང (answer to a question inside item 21).
- 1665-1675: nested groupings under བསྡུ་བ. Parts 1-2 of the five at 1669 and part 1 of the two at 1667 open without a full ordinal heading; part 5 (1673) has no ordinal.
- 2002: parts 2 and 3 (རྒྱུད་ཀྱི་ཚུལ་ཁྲིམས, བསླབ་བྱ) dismissed together with སྔར་ལྟར་རོ; two rows.
- 2012-2018: seven points of གཉིས་ under སྤྱི་དོན have no enumeration (དུ་མ་ཡོད), so enum ? and count ?.
- 2016: five one-line mappings onto root words.
- 1933 / 1943: སྤྱི་དོན and ངག་དོན are used as headings with no enumerating sentence: rows without ordinals, enum ? count ?. They are needed as the parent of the five at 1933.

## Deliberately excluded
- གཞུང་ཚན་དང་པོ / གཉིས་པ / གསུམ་པ (1485-1487, 1705-1707): per-passage glosses inside ངག་དོན, never announced.
- 1621-1631 nine རྗེས་བཅས; 1651 and 1826 the five lists of acts; 1671 and 1673 pairs mapped only as དང་པོ་ཡིན / གཉིས་པ་ཡིན; 1675-1679 alternative two-fold groupings.
- 1773-1809 kinds of མ་ནིང, including དང་པོ་ལ་ཡང (1773) and གཉིས་པ་དེ་ལ་ཡང་ལྔ (1807): treated as doctrinal content. This is the most debatable exclusion.
- 1849 three kinds of མཛེས་པའི་བར་ཆད; 1887 four requirements of རུང་བ.
- 1921-1931 མཐའ་དཔྱད / རང་ལུགས / དག་དོན, and the ངག་དོན at 1978 closing the ཁའི་གནས་པ passage: no enumeration and no parent heading.
