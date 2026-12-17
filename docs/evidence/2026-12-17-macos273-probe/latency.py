import json,statistics as s,datetime as dt
import os; R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../2026-11-18-pro-bench/runs/')
O=R+'os273_interleave_'
def shards(f):
    out=[]
    for l in open(f):
        if not l.strip(): continue
        r=json.loads(l)
        if 'header' in r: out.append((r['started'],[])); continue
        out[-1][1].append(r)
    return out
K=lambda r:(r['locale'],r['sit'],r['intensity'],r['style'])
base={K(r):r for _,rs in shards(R+'p1g1_cand_fixed.jsonl') for r in rs}
jst=lambda z:(dt.datetime.fromisoformat(z.replace('Z','+00:00'))+dt.timedelta(hours=9)).strftime('%H:%M')
def gm(v): return s.geometric_mean(v)
print('SENDABLE per shard, 27.3 vs the same cells on 27.2.1')
for name,f in [('first',R+'os273_sendable.jsonl'),('recheck',R+'os273_latency_recheck.jsonl'),('third',R+'os273_latency_calm.jsonl'),('inter s20',O+'2-s20.jsonl'),('inter s8',O+'4-s8.jsonl')]:
    for st,rs in shards(f):
        ra=[r['ms']/base[K(r)]['ms'] for r in rs]
        rc=[(r['ms']/max(1,sum(map(len,r['texts']))))/(base[K(r)]['ms']/max(1,sum(map(len,base[K(r)]['texts'])))) for r in rs if r['texts'] and base[K(r)]['texts']]
        print(f"{name:10} {jst(st)} n={len(rs)} med {s.median(r['ms'] for r in rs)/1000:5.1f} vs {s.median(base[K(r)]['ms'] for r in rs)/1000:4.1f}  total {sum(r['ms'] for r in rs)/1000:4.0f} vs {sum(base[K(r)]['ms'] for r in rs)/1000:4.0f}  paired med {s.median(ra):.2f} gm {gm(ra):.2f}  per-char gm {gm(rc):.2f}")
print('REWRITE vs the 1.9.0 control on 27.2.1, paired by draft')
bb={}
for _,rs in shards(R+'p3dev_control190_rewrite5.jsonl'):
    for r in rs: bb.setdefault((r['locale'],r['id']),[]).append(r['ms'])
for name,f in [('morning',R+'os273_rewrite.jsonl'),('inter 1',O+'1-rw.jsonl'),('inter 3',O+'3-rw.jsonl'),('inter 5',O+'5-rw.jsonl')]:
    for st,rs in shards(f):
        ra=[r['ms']/s.median(bb[(r['locale'],r['id'])]) for r in rs if (r['locale'],r['id']) in bb]
        print(f"{name:10} {jst(st)} n={len(rs)} med {s.median(r['ms'] for r in rs)/1000:.2f} paired n={len(ra)} med {s.median(ra):.2f} gm {gm(ra):.2f}")
