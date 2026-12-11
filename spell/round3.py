import json, sys
from asr_words import check
import words
words.SAME.update({'analyse': 'analyze', 'defence': 'defense', 'aeroplane': 'airplane', 'fulfil': 'fulfill', 'memorise': 'memorize',
                   'harbour': 'harbor', 'colour': 'color', 'centre': 'center', 'offence': 'offense', 'travelled': 'traveled',
                   'paralyse': 'paralyze', 'sceptical': 'skeptical', 'enrol': 'enroll', 'neighbour': 'neighbor'})
R = [
 ('again', 'Can we play that game again?', 'again'), ('once', 'Once upon a time there was a king.', 'once'),
 ('busy', 'The shops are very busy today.', 'busy'), ('brother', 'My brother is older than me.', 'brother'),
 ('mother', 'Her mother is a nurse.', 'mother'), ('laugh', 'The joke made me laugh.', 'laff'),
 ('sugar', 'Do you take sugar in your tea?', 'shugger'), ('every', 'I brush my teeth every night.', 'evry'),
 ('school', 'School starts at nine.', 'skool'), ('garden', 'We grow carrots in the garden.', 'gardn'),
 ('harbour', 'The ship is in the harbour.', 'harber'), ('memorise', 'Can you memorise your times tables?', 'memmorize'),
 ('necessary', 'It is necessary to wear a helmet.', 'nessusserry'), ('analyse', 'Scientists analyse the results.', 'annalize'),
 ('defence', 'The team has a strong defence.', 'difence'), ('aeroplane', 'The aeroplane flew over the clouds.', 'airoplane'),
 ('fulfil', 'I will fulfil my promise.', 'fulfill'), ('offence', 'Stealing is an offence.', 'uffence'),
 ('travelled', 'They travelled all over the world.', 'travveld'), ('sceptical', 'Dad was sceptical about the plan.', 'skeptikal'),
 ('paralyse', 'Fear can paralyse you.', 'parralize'), ('enrol', 'You can enrol in the club.', 'enroll'),
]
out = []
for w, s, sp in R:
    row = check(w, s, sp); out.append(dict(word=w, sentence=s, speech=sp, results=row))
    b = row['beeper/word/whisper'][1] or row['beeper/sentence/whisper'][1]; a = row['ay/word/whisper'][1] or row['ay/sentence/whisper'][1]
    print('%-10s %-12s %s %s' % (w, sp, 'PASS' if a and b else 'fail', ' '.join('Y' if ok else '.' for t, ok in row.values())),
          '| B:', row['beeper/sentence/whisper'][0][:40], '| A:', row['ay/sentence/whisper'][0][:40], flush=True)
json.dump(out, open('asr_round3.json', 'w'), indent=1)
