#!/usr/bin/env python3
"""extracted JSON -> ordered, numbered entries -> the two installable files.

  python3 -I build.py <extract.py output>
"""
import json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.dirname(HERE)
TRANSLATOR = 'M. Muhsin Khan'

rows = json.load(open(sys.argv[1], encoding='utf-8'))
topics = {}
for r in rows: topics.setdefault(r['topic'], []).append(r)
# Spread every topic evenly over the year, so that neighbouring days differ.
spread = [((i + .5) / len(v) + k * 1e-6, r) for k, v in enumerate(topics.values()) for i, r in enumerate(v)]
order = [r for _, r in sorted(spread, key=lambda x: x[0])]
first = next(r for r in order if r['number'] == 54)            # the year opens with the hadith of intentions
order.remove(first); order.insert(0, first)

entries = []
for i, r in enumerate(order, 1):
    full, shown = r['arabicFull'], r['arabic']
    core = shown[:-1] if shown.endswith('.') and shown not in full else shown
    a = full.index(core)
    who = re.sub(r'^Narrated\s+', '', r['narrator'])
    who = re.sub(r':(?=\s*\(|$)', '', who).strip()
    entries.append({'id': i, 'number': r['number'], 'arabicFull': full, 'show': [a, a + len(core)], 'english': r['english'],
                    'translator': TRANSLATOR, 'narrator': who, 'bookEn': r['bookEn'], 'bookAr': r['bookAr'],
                    'topic': r['topic'], 'link': f"https://sunnah.com/bukhari:{r['number']}"})

data = '[\n' + ',\n'.join(json.dumps(e, ensure_ascii=False, separators=(',', ':')) for e in entries) + '\n]'
open(os.path.join(OUT, 'hadiths.json'), 'w', encoding='utf-8').write(data + '\n')
js = open(os.path.join(HERE, 'widget.src.js'), encoding='utf-8').read().replace('/*HADITHS*/[]', data)
name = 'Hadith of the Day'
open(os.path.join(OUT, name + '.js'), 'w', encoding='utf-8').write(js)
script = '\n'.join(js.split('\n')[3:])                          # the .scriptable format keeps the icon outside the script
json.dump({'always_run_in_app': False, 'icon': {'color': 'deep-green', 'glyph': 'book-open'}, 'name': name,
           'script': script, 'share_sheet_inputs': []},
          open(os.path.join(OUT, name + '.scriptable'), 'w', encoding='utf-8'), ensure_ascii=False)
print(len(entries), 'entries;', len(js.encode()) // 1024, 'KB')
