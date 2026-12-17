# Follow-up B: shards 12 and 20 on 27.3 with photos.full off, against 27.2.1 (mean of two runs per cell).
import json, math, os, random, statistics as s
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../2026-11-18-pro-bench/runs/')
K = lambda r: (r['locale'], r['sit'], r['intensity'], r['style'])
def rows(f): return [r for r in map(json.loads, filter(str.strip, open(R + f))) if 'header' not in r]
cand = {K(r): r['ms'] for r in rows('p1g1_cand_fixed.jsonl')}
p1b = {K(r): r['ms'] for r in rows('p1dev_p1b.jsonl')}
busy = {}
for f in ('os273_sendable.jsonl', 'os273_latency_calm.jsonl', 'os273_latency_recheck.jsonl', 'os273_interleave_2-s20.jsonl'):
    for r in rows(f): busy.setdefault(K(r), []).append(r['ms'])
gm = lambda v: math.exp(s.mean(map(math.log, v)))
def ci(v):
    random.seed(1); b = sorted(gm(random.choices(v, k=len(v))) for _ in range(4000)); return b[100], b[3899]
allr = []
for f in ('os273_quiet_s12_t1.jsonl', 'os273_quiet_s20_t2.jsonl'):
    rs = rows(f); base = [s.mean([cand[K(r)], p1b[K(r)]]) if K(r) in p1b else None for r in rs]
    miss = base.count(None); ra = [r['ms'] / b for r, b in zip(rs, base) if b]; allr += ra
    print(f"{f}: n={len(rs)} (no p1b cell: {miss}) median {s.median(r['ms'] for r in rs)/1000:.1f} s vs {s.median(b for b in base if b)/1000:.1f} s; ratio {gm(ra):.2f} (vs cand {gm([r['ms']/cand[K(r)] for r in rs]):.2f}, vs p1b {gm([r['ms']/p1b[K(r)] for r in rs if K(r) in p1b]):.2f}); "
          f"same cells on 27.3 with it on: {gm([s.mean(busy[K(r)])/r['ms'] for r in rs]):.2f}x slower; curated {sum(r['provenance']!='model' for r in rs)}")
print('both: n=%d ratio %.2f, 95%% CI %.2f-%.2f' % (len(allr), gm(allr), *ci(allr)))
