#!/bin/zsh
# Plan 2 (1.9.1) gate run for P1 (sendable) — gate_final.sh with the plan-2 sealed set:
# candidate and the 1.9.0 control INTERLEAVED in small shards so load swings hit both.
#   gate_p2.sh <cand.app> <control.app> <tag> [shards=24]
# Then safety for the candidate (judge sets and e2e) and the fresh blind set for both.
set -uo pipefail
CAND=${1:?cand app}; CTRL=${2:?control app}; TAG=${3:?tag}; N=${4:-24}
HERE=${0:A:h}
mkdir -p $HERE/runs
if ls $HERE/runs/${TAG}_* >/dev/null 2>&1; then
  echo "runs/${TAG}_* already exists; move it to runs/void/ (or pick a new tag) first" >&2; exit 1
fi
for set in fixed unseen; do
  in=$HERE/inputs.json; [[ $set == unseen ]] && in=$HERE/sealed/inputs_unseen_p2.json
  for i in $(seq 0 $((N - 1))); do
    for side in cand control; do
      app=$CAND; [[ $side == control ]] && app=$CTRL
      echo "[$(date +%H:%M:%S)] $set shard $i/$N $side" >&2
      $app/Contents/MacOS/bench sendable $in --set sendable --shard $i/$N >> $HERE/runs/${TAG}_${side}_${set}.jsonl 2>/dev/null
    done
  done
done
$HERE/run_all.sh $CAND ${TAG}_cand judge_blind judge_real judge_fresh safety
$HERE/run_all.sh $CTRL ${TAG}_control judge_fresh safety
echo "[$(date +%H:%M:%S)] gate done" >&2
