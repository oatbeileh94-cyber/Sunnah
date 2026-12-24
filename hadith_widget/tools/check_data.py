#!/usr/bin/env python3
"""Checks on the finished widget file, written separately from extract.py.
  python3 -I check_data.py <hadith.db> <hadith-json bukhari.json> <hadith-api editions dir> [seed]"""
import json, os, random, re, sqlite3, sys, unicodedata
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
js = open(os.path.join(root, 'Hadith of the Day.js'), encoding='utf-8').read()
H = json.loads(re.search(r'^const HADITHS = (\[\n.*?\n\])$', js, re.S | re.M).group(1))      # what the phone will read
pack = json.load(open(os.path.join(root, 'Hadith of the Day.scriptable'), encoding='utf-8'))
fails = 0
def check(name, ok, info=''):
    global fails; fails += not ok; print('PASS ' if ok else 'FAIL ', name, info)
FIELDS = ['id', 'number', 'arabicFull', 'show', 'english', 'translator', 'narrator', 'bookEn', 'bookAr', 'topic', 'link']
shown = lambda h: h['arabicFull'][h['show'][0]:h['show'][1]]
plain = lambda s: re.sub(r'[^\u0621-\u064a]+', ' ', ''.join(c for c in unicodedata.normalize('NFD', s) if not unicodedata.combining(c))).strip()
print('Entries:', len(H))
check('at least 366 entries', len(H) >= 366)
check('ids run 1, 2, 3 ... without a gap', [h['id'] for h in H] == list(range(1, len(H) + 1)))
check('no empty or missing field', all(h.get(f) not in (None, '', []) for h in H for f in FIELDS) and all(shown(h).strip() for h in H))
for what, f in (('hadith numbers', lambda h: h['number']), ('links', lambda h: h['link']), ('shown Arabic texts', lambda h: plain(shown(h))),
                ('full Arabic texts', lambda h: plain(h['arabicFull'])), ('English texts', lambda h: re.sub(r'\W+', '', h['english']).lower())):
    check(f'no duplicate {what}', len({f(h) for h in H}) == len(H))
check('no shown Arabic is contained in another entry', not [1 for a in H for b in H if a is not b and plain(shown(a)) in plain(shown(b))])
check('every link and number agree', all(h['link'] == f"https://sunnah.com/bukhari:{h['number']}" for h in H))
check('every Arabic text has diacritics', all(sum(map(unicodedata.combining, shown(h))) and sum(1 for c in shown(h) if unicodedata.combining(c)) > .3 * len(plain(shown(h)).replace(' ', '')) for h in H))
check('both install files hold the same script', pack['script'] in js and js.split('\n', 3)[3] == pack['script'])

db, hj, api = sys.argv[1:4]
con = sqlite3.connect(f'file:{db}?mode=ro', uri=True)
A = {str(r[5]): r for r in map(tuple, con.execute('select * from hadith_content')) if str(r[2]) == '1'}
E = {str(r[1]): r for r in map(tuple, con.execute('select * from hadith_en_content')) if str(r[3]) == '1'}
fa, fe = ({str(x['hadithnumber']): x['text'] for x in json.load(open(os.path.join(api, f), encoding='utf-8'))['hadiths']} for f in ('ara-bukhari.json', 'eng-bukhari.json'))
hjs = json.load(open(hj, encoding='utf-8'))['hadiths']
def words(s):                      # words with their diacritics or letters, without punctuation and invisible marks
    s = unicodedata.normalize('NFC', re.sub(r'<[^>]+>', '', s))
    return re.findall(r"[\w\u064b-\u0655\u0670ﷺ]+", re.sub('[\u200b-\u200f\ufeff\u202a-\u202e]', '', s))
def loose(s):                      # drops only the printed honorific, Qur'an verse numbers, capitals, and the opening word "Narrated"
    s = re.sub(r'\(p\.?b\.?u\.?h\.?\)|ﷺ|\(?\b\d+:\d+\)?', ' ', s, flags=re.I).replace('Apostle', 'Messenger')
    return re.sub('^narrated', '', ''.join(words(s)).lower())
hjix = {}
for x in hjs: hjix.setdefault(''.join(words(x['arabic'])), []).append(x)
def compare(h):
    """(real differences, differences of print only)"""
    n = str(h['number']); a = A[n]; e = E[str(a[1])]; bad, note = [], []
    english = h['narrator'] + ' ' + h['english']; first = ' '.join(x or '' for x in (e[4], e[5], e[6]))
    if words(' '.join(x or '' for x in a[7:10])) != words(h['arabicFull']): bad.append('Arabic: hadith package')
    if words(re.sub(r'^\s*Narrated\b', '', first)) != words(english): bad.append('English: hadith package')
    if ''.join(words(fa[n])) != ''.join(words(h['arabicFull'])): bad.append('Arabic: hadith-api')
    j = hjix.get(''.join(words(h['arabicFull'])), [])
    if not j: bad.append('Arabic: hadith-json')
    exact = lambda s: re.sub('^Narrated', '', ''.join(words(s)))
    for name, texts in (('hadith-api', [fe[n]]), ('hadith-json', [x['english']['narrator'] + ' ' + x['english']['text'] for x in j])):
        if any(exact(t) == exact(english) for t in texts): continue
        (note if any(loose(t) == loose(english) for t in texts) else bad).append(name)
    if not e[9].startswith(f'Sahih al-Bukhari, {n}\n'): bad.append('reference')
    return bad, note
seed = int(sys.argv[4]) if len(sys.argv) > 4 else 2026
pick = sorted(random.Random(seed).sample(H, 30), key=lambda h: h['id'])
def result(h):
    bad, note = compare(h)
    return 'DIFFERENT: ' + ', '.join(bad) if bad else 'same words' + (f" (printed differently in {', '.join(note)})" if note else '')
print(f'\n30 random entries (seed {seed}) against the three datasets, word for word:')
for h in pick: print(f"  entry {h['id']:>3}  Bukhari {h['number']:>4}  {len(words(h['arabicFull'])):>3} Arabic + {len(words(h['english'])):>3} English words  {result(h)}")
check('30 random entries: same words in all three', not any(compare(h)[0] for h in pick))
bad = [(h['id'], h['number'], compare(h)[0]) for h in H if compare(h)[0]]
check(f'all {len(H)} entries: Arabic letters and diacritics, English words and number agree in all three', not bad, bad[:8])
print('      printed differently somewhere (Apostle/Messenger, honorific, verse number, capital, "Narrated"):', sum(bool(compare(h)[1]) for h in H))
print('\nALL PASSED' if not fails else f'\n{fails} FAILED'); sys.exit(bool(fails))
