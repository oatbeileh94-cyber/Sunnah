#!/usr/bin/env python3
"""Copy the selected hadiths out of three published datasets, unchanged.

A hadith is accepted only if all three datasets agree on
  * its sunnah.com reference number,
  * every Arabic letter and diacritic,
  * its English words (the only differences allowed: Apostle/Messenger, the
    honorific after the Prophet's name, and quote marks).
Text is never written or edited here. The shown Arabic is a slice of the
source; English changes are limited to white space, stray markup tags and
moving a leading note such as "(the wife of the Prophet)" to the narrator field.

  python3 -I extract.py <hadith.db> <hadith-json bukhari.json> <hadith-api editions dir> <out.json>
"""
import collections, json, os, re, sqlite3, sys, unicodedata
HERE = os.path.dirname(os.path.abspath(__file__))
INVISIBLE = re.compile('[\u200b-\u200f\ufeff\u202a-\u202e]')

def letters(s):
    """Letters and diacritics only: no space, punctuation or markup."""
    s = INVISIBLE.sub('', re.sub(r'<[^>]+>', '', s or ''))
    return ''.join(c for c in unicodedata.normalize('NFC', s) if unicodedata.category(c)[0] in 'LM')

def english_key(s):
    s = re.sub(r'\(ﷺ\)|ﷺ|[‘’`\'"]', '', s or '')
    s = re.sub(r'Apostle|Messenger', 'M', s)
    return letters(re.sub(r'\(p\.?b\.?u\.?h\.?\)', '', s, flags=re.I)).lower()

def bare_map(s):
    """Undiacritised text, plus for each of its characters the source index."""
    out, idx = [], []
    for i, ch in enumerate(s):
        for c in unicodedata.normalize('NFD', ch):
            if unicodedata.category(c) in ('Mn', 'Cf'): continue
            if not '\u0621' <= c <= '\u064a': c = ' '
            if c == ' ' and (not out or out[-1] == ' '): continue
            out.append(c); idx.append(i)
    return ''.join(out), idx

def tidy_ar(s): return re.sub(r'\s+', ' ', INVISIBLE.sub('', re.sub(r'<[^>]+>', '', s))).strip()
def tidy_en(s): return re.sub(r' +([.,;:!?])', r'\1', re.sub(r'\s+', ' ', re.sub(r'</?[a-zA-Z][^>]*>', '', INVISIBLE.sub('', s)))).strip()
def trim_ends(s):
    s = re.sub(r'^[\s"“”«»‏.,،؛:ـ\-]+', '', s)
    return re.sub(r'[\s"“”،؛:,ـ\-]+$', '', re.sub(r'[\s".“”]+$', '.', s))

def load(hj, api):
    api = [{str(h['hadithnumber']): h['text'] for h in json.load(open(os.path.join(api, f), encoding='utf-8'))['hadiths']}
           for f in ('ara-bukhari.json', 'eng-bukhari.json')]
    return json.load(open(hj, encoding='utf-8'))['hadiths'], *api

def main(db, hj, api, out):
    con = sqlite3.connect(f'file:{db}?mode=ro', uri=True)
    hjs, fa, fe = load(hj, api)
    ar = {}
    for r in con.execute('select * from hadith_content'):
        r = r[1:10]
        if str(r[1]) == '1': ar.setdefault(str(r[4]), []).append(r)
    en = {str(r[1]): r[1:] for r in con.execute('select * from hadith_en_content') if str(r[3]) == '1'}
    books = {r[0]: r for r in con.execute('select id,display_number,title,title_en from book where collection_id=1')}
    jix = collections.defaultdict(list)
    for h in hjs: jix[letters(h['arabic'])].append(h)
    sel = json.load(open(os.path.join(HERE, 'selection.json'), encoding='utf-8'))
    rng = json.load(open(os.path.join(HERE, 'ranges.json'), encoding='utf-8'))
    res, bad = [], []
    for topic, nums in sel.items():
        for n in map(str, nums):
            try:
                assert len(ar.get(n, [])) == 1, 'number not unique in the source'
                urn, _, book, _, _, _, pre, content, post = ar[n][0]
                e = en[str(urn)]; epre, econ, epost, ref = (e[i] or '' for i in (3, 4, 5, 8))
                full = ' '.join(x for x in (pre, content, post or '') if x)
                eng = ' '.join((epre, econ, epost))
                assert ref.startswith(f'Sahih al-Bukhari, {n}\n'), 'reference field differs'
                assert letters(fa.get(n)) == letters(full), 'Arabic differs from hadith-api'
                assert english_key(fe.get(n)) == english_key(eng), 'English differs from hadith-api'
                assert any(english_key(h['english']['narrator'] + h['english']['text']) == english_key(eng)
                           for h in jix[letters(full)]), 'no match in hadith-json'
                b, idx = bare_map(full)
                r = rng.get(n, {})
                a = len(pre) + 1 if pre else 0
                z = a + len(content)
                if 'from' in r:
                    k = b.find(r['from']); assert k >= 0, "'from' phrase not found"; a = idx[k]
                if 'to' in r:
                    k = b.find(r['to'], b.find(r.get('from', ''))); assert k >= 0, "'to' phrase not found"; z = idx[k]
                if 'through' in r:
                    k = b.rfind(r['through']); assert k >= 0, "'through' phrase not found"
                    z = idx[k + len(r['through']) - 1] + 1
                    while z < len(full) and unicodedata.category(full[z]) == 'Mn': z += 1
                fullc = tidy_ar(full); shown = trim_ends(tidy_ar(full[a:z]))
                assert letters(shown) in letters(fullc) and shown.rstrip('.') in fullc, 'shown text is not a slice'
                body = tidy_en(econ + ' ' + epost); who = tidy_en(epre)
                m = re.match(r'\((?!ﷺ)[^)]*\)\s*:?\s*', body)      # "(the wife of the Prophet)" belongs to the narrator line
                if m and who: who += ' ' + m.group().strip(); body = body[m.end():]
                bk = books[int(float(book))]
                res.append(dict(number=int(n), topic=topic, arabic=shown, arabicFull=fullc, english=body, narrator=who,
                                bookAr=tidy_ar(bk[2]), bookEn=tidy_en(bk[3]), bookNumber=bk[1]))
            except (AssertionError, KeyError) as x: bad.append((n, repr(x)))
    json.dump(res, open(out, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(len(res), 'accepted;', len(bad), 'rejected', bad)

if __name__ == '__main__': main(*sys.argv[1:])
