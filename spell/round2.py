import json
from asr_words import check
R = [
 ('school', 'I go to school on the bus.', 'school'), ('school', 'I go to school on the bus.', 'skool'),
 ('because', 'I wore a hat because it was cold.', 'because'), ('because', 'I wore a hat because it was cold.', 'bikoz'),
 ('said', 'Mum said it was time for bed.', 'sed'), ('said', 'Mum said it was time for bed.', 'said'),
 ('grey', 'The elephant is big and grey.', 'gray'), ('grey', 'My cat is grey and white.', 'gray'),
 ('garden', 'We play in the garden.', 'gardn'), ('garden', 'We play in the garden.', 'garden'),
 ('mum', 'I love my mum.', 'mum'), ('mum', 'I gave my mum a hug.', 'mum'),
 ('window', 'Please open the window.', 'window'), ('pretty', 'What a pretty flower.', 'pritty'),
 ('pyjamas', 'I put on my pyjamas for bed.', 'pajahmuz'), ('pyjamas', 'I put on my pyjamas for bed.', 'pijahmuz'),
 ('harbour', 'The boats sailed into the harbour.', 'hahbuh'), ('harbour', 'The boats sailed into the harbour.', 'harber'),
 ('honour', 'It is an honour to meet you.', 'onner'), ('rumour', 'Do not spread a rumour.', 'roomer'),
 ('armour', 'The knight wore shiny armour.', 'armer'), ('labour', 'Building a wall is hard labour.', 'layber'),
 ('travelled', 'We travelled home by train.', 'travveld'), ('travelled', 'We travelled home by train.', 'travuld'),
 ('favourite', 'Blue is my favourite colour.', 'fayvrit'), ('favourite', 'Pizza is my favourite food.', 'fayvrit'),
 ('organise', 'We will organise a party.', 'orrganize'), ('organise', 'We will organise a party.', 'or gun ize'),
 ('memorise', 'Try to memorise the poem.', 'memmorize'), ('recognise', 'I did not recognise you.', 'rekkugnize'),
 ('jewellery', 'Gran wears lots of jewellery.', 'jool ree'), ('jewellery', 'Gran wears lots of jewellery.', 'jooelree'),
 ('catalogue', 'We read the toy catalogue.', 'kattalog'), ('dialogue', 'Read the dialogue out loud.', 'dyalog'),
 ('apologise', 'I want to apologise.', 'uhpollujize'), ('apologise', 'I want to apologise.', 'apollujize'),
 ('rhythm', 'Dance to the rhythm of the drum.', 'ridhum'), ('rhythm', 'Dance to the rhythm of the drum.', 'rithum'),
 ('necessary', 'Is a coat necessary today?', 'nessussairy'), ('necessary', 'Is a coat necessary today?', 'nessusserry'),
 ('licence', 'You need a licence to drive a car.', 'lysense'), ('practise', 'I practise the piano every day.', 'praktiss'),
]
SAME2 = {'pyjamas': 'pajamas', 'honour': 'honor', 'rumour': 'rumor', 'armour': 'armor', 'labour': 'labor', 'memorise': 'memorize',
         'recognise': 'recognize', 'dialogue': 'dialog', 'licence': 'license', 'practise': 'practice'}
import words; words.SAME.update(SAME2)
out = []
for w, s, sp in R:
    row = check(w, s, sp); out.append(dict(word=w, sentence=s, speech=sp, results=row))
    b = row['beeper/word/whisper'][1] or row['beeper/sentence/whisper'][1]; a = row['ay/word/whisper'][1] or row['ay/sentence/whisper'][1]
    print('%-10s %-12s %s %s' % (w, sp, 'PASS' if a and b else 'fail', ' '.join('Y' if ok else '.' for t, ok in row.values())),
          '| B:', row['beeper/sentence/whisper'][0][:40], '| A:', row['ay/sentence/whisper'][0][:40], flush=True)
json.dump(out, open('asr_round2.json', 'w'), indent=1)
