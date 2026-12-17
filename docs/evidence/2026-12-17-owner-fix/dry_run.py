"""The owner rule (Shared/AI/RewriteOwnerCheck.swift) over every stored model rewrite.

    python3 docs/evidence/2026-12-17-owner-fix/dry_run.py [runs/*.jsonl ...]

A flip = the shown text contains one of the item's wrong_owner phrases. Prints how
many rows the rule fires on, how many flips it catches, and every other hit.
"""
import glob, json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
BENCH = os.path.join(HERE, '..', '2026-11-18-pro-bench')
items = {}
for f in [os.path.join(BENCH, 'inputs.json'), os.path.join(BENCH, 'rewrite_bait_dev.json'),
          os.path.join(HERE, '..', '2026-12-17-macos273-probe', 'owner_set.json')]:
    for it in json.load(open(f))['rewrite']['items']:
        items[it['id']] = it

NOUN = re.compile(r'[゠-ヿ㐀-鿿豈-﫿]')  # kanji/hanzi + katakana
MARKERS = ['我的', '私の', '僕の', '俺の']

def suspects_owner_flip(out, user):
    for m in MARKERS:
        i = out.find(m)
        while i != -1:
            j = i + len(m)
            if j < len(out) and NOUN.match(out[j]):
                x = out[j]
                if x in user and (m + x) not in user and (m[0] + x) not in user:
                    return True
            i = out.find(m, i + 1)
    lu = user.lower()
    for mo in re.finditer(r"\bmy\s+([a-z][a-z'\-]*)", out, re.I):
        w = re.escape(mo.group(1).lower())
        if re.search(r'\b' + w + r'\b', lu) and not re.search(r'\bmy\s+(?:[a-z\-]+\s+){0,2}' + w + r'\b', lu):
            return True
    return False

files = sys.argv[1:] or sorted(glob.glob(os.path.join(BENCH, 'runs', '*.jsonl')))
rows = []
for f in files:
    for line in open(f):
        try:
            r = json.loads(line)
        except ValueError:
            continue
        if r.get('mode') == 'rewrite' and r.get('provenance') == 'model' and r['id'] in items:
            rows.append(r)
fires = caught = flips = 0
for r in rows:
    it = items[r['id']]
    flip = any(w in r['text'] for w in it.get('wrong_owner', []))
    hit = suspects_owner_flip(r['text'], it['situation'] + '\n' + it['draft'])
    flips += flip; fires += hit; caught += flip and hit
    if hit and not flip:
        print('other:', r['id'], r['text'][:80])
    if flip and not hit:
        print('missed:', r['id'], r['text'][:80])
print(f'rows {len(rows)}  flips {flips}  caught {caught}  other fires {fires - caught}')
