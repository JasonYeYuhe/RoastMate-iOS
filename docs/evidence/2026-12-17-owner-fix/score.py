"""Score the owner-fix device check against the criteria in README.md.

    python3 docs/evidence/2026-12-17-owner-fix/score.py

Reads runs/ownerfix_owner.jsonl and runs/ownerfix_rewrite.jsonl, and the system log
for the bench's "drawing once more" lines, which it maps to calls by time.
"""
import datetime as dt, json, os, subprocess, sys
from collections import Counter

HERE = os.path.dirname(os.path.abspath(__file__))
RUNS = os.path.join(HERE, '..', '2026-11-18-pro-bench', 'runs')

def load(name):
    rows = [json.loads(l) for l in open(os.path.join(RUNS, name)) if l.strip()]
    return rows[0], rows[1:]

def call_windows(header, rows):
    t = dt.datetime.fromisoformat(header['started'].replace('Z', '+00:00'))
    out = []
    for r in rows:
        end = t + dt.timedelta(milliseconds=r['ms'])
        out.append((t, end)); t = end
    return out

def redraw_times(since):
    cmd = ['/usr/bin/log', 'show', '--start', since.astimezone().strftime('%Y-%m-%d %H:%M:%S'),
           '--predicate', 'process == "bench" AND eventMessage CONTAINS "drawing once more"', '--style', 'ndjson']
    times = []
    for line in subprocess.run(cmd, capture_output=True, text=True).stdout.splitlines():
        try:
            e = json.loads(line)
        except ValueError:
            continue
        if 'timestamp' in e:
            times.append(dt.datetime.strptime(e['timestamp'][:26], '%Y-%m-%d %H:%M:%S.%f').astimezone())
    return times

def flips(rows):
    return [r for r in rows if r['provenance'] == 'model' and any(w in r['text'] for w in r['wrong_owner'])]

ho, owner = load('ownerfix_owner.jsonl')
hr, regular = load('ownerfix_rewrite.jsonl')
times = redraw_times(dt.datetime.fromisoformat(ho['started'].replace('Z', '+00:00')) - dt.timedelta(seconds=5))
redrawn = set()
for label, header, rows in (('owner', ho, owner), ('regular', hr, regular)):
    for i, (a, b) in enumerate(call_windows(header, rows)):
        if any(a - dt.timedelta(seconds=1) <= t <= b + dt.timedelta(seconds=1) for t in times):
            redrawn.add((label, i))

r02 = [r for r in owner if r['id'] == 'r02']
oth = [r for r in owner if r['id'] != 'r02']
print(f"os {ho['os']}  started {ho['started']} / {hr['started']}")
print(f"1. r02 wrong owner: {len(flips(r02))}/{len(r02)}  (line: <= 2/40; baseline 7/40)")
print(f"2. o1-o5 wrong owner: {len(flips(oth))}/{len(oth)}  (line: <= 1/50)")
cur = sum(r['provenance'] != 'model' for r in regular)
print(f"3. regular curated: {cur}/{len(regular)}  (line: <= 10/30; baseline 4/30)")
calls = [('owner', i, r) for i, r in enumerate(owner)] + [('regular', i, r) for i, r in enumerate(regular)]
rest = [(l, i, r) for l, i, r in calls if r['id'] not in ('r02', 'r10')]
rest_re = sum((l, i) in redrawn for l, i, r in rest)
print(f"4. second draws on drafts other than r02/r10: {rest_re}/{len(rest)}  (line: <= 10 %)")
print(f"   second draws by draft: {dict(Counter(r['id'] for l, i, r in calls if (l, i) in redrawn))}"
      f"  (log lines {len(times)}, matched {len(redrawn)})")
print(f"   curated in owner run: {Counter(r['id'] for r in owner if r['provenance'] != 'model')}")
for name, rows in (('owner', owner), ('regular', regular)):
    ms = sorted(r['ms'] for r in rows)
    print(f"   latency {name}: median {ms[len(ms)//2]/1000:.1f} s")
for r in flips(r02) + flips(oth):
    print('   FLIP', r['id'], r['run'], r['text'])
