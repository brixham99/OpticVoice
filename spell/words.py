# Graded UK word lists for the Spelling Bee game, as in say128.bas: (word, speech text, sentence).
# '*' in the sentence is the word: shown as a gap, spoken as the speech text.
LEVELS = [
 ('Level 1 (about 7-8)', [
  ('colour', 'colour', 'What * is your coat?'), ('friend', 'friend', 'My best * lives next door.'),
  ('said', 'said', 'Mum * it was time for bed.'), ('people', 'people', 'Lots of * came to the fair.'),
  ('water', 'water', 'Please may I have some *?'), ('busy', 'busy', 'The shops are very * today.'),
  ('laugh', 'laff', 'The joke made me *.'), ('brother', 'brother', 'My * is older than me.'),
 ]),
 ('Level 2 (about 8-9)', [
  ('centre', 'senter', 'The ball landed in the * of the pitch.'), ('metre', 'meeter', 'The table is one * long.'),
  ('neighbour', 'nayber', 'Our * has a fluffy cat.'), ('flavour', 'flayver', 'Which * of crisps do you like?'),
  ('autumn', 'autumn', 'Leaves fall from the trees in *.'), ('believe', 'beleev', 'I * you can do it.'),
  ('humour', 'yoomer', 'Grandad has a great sense of *.'), ('honour', 'onner', 'It is an * to meet you.'),
 ]),
 ('Level 3 (about 10-11)', [
  ('theatre', 'theeuhter', 'We saw a play at the *.'), ('behaviour', 'behavior', 'The class won a prize for good *.'),
  ('programme', 'program', 'Did you watch that * on television?'), ('realise', 'reeuhlize', 'I did not * it was so late.'),
  ('recognise', 'rekkugnize', 'I did not * you.'), ('practise', 'praktiss', 'I * the piano every day.'),
  ('necessary', 'nessusserry', 'It is * to wear a helmet.'), ('analyse', 'annalize', 'Scientists * the results.'),
 ]),
]
# what the recognisers may write for the same spoken word (US spellings)
SAME = {'colour': 'color', 'centre': 'center', 'metre': 'meter', 'neighbour': 'neighbor', 'flavour': 'flavor',
        'humour': 'humor', 'honour': 'honor', 'theatre': 'theater', 'behaviour': 'behavior', 'programme': 'program',
        'realise': 'realize', 'recognise': 'recognize', 'practise': 'practice', 'analyse': 'analyze'}
