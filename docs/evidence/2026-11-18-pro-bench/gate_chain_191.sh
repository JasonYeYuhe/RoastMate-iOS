#!/bin/zsh
# Plan 2 on-device gates, in order: P2 (simulator) then P1 (sendable + safety).
# Run detached:  tmux new -d -s rm191gates "caffeinate -i ./gate_chain_191.sh"
# Criteria: README "Gate criteria declared before the runs (12-01 22:25)".
set -uo pipefail
HERE=${0:A:h}; BB=$HOME/Library/Caches/RoastMate-build/bench-p2
CAND=$BB/cand191.app; CTRL=$BB/control190.app
cd $HERE
LOG=$HERE/runs/gate_chain_191.log
for t in p2g1 p1g1; do
  if ls runs/${t}_* >/dev/null 2>&1; then echo "runs/${t}_* exists; refusing" >> $LOG; exit 1; fi
done
{
  echo "[$(date +%F' '%T)] start; load $(sysctl -n vm.loadavg)"
  for r in 1 2 3; do
    for side in control cand; do
      app=$CTRL; [[ $side == cand ]] && app=$CAND
      echo "[$(date +%T)] P2 fixed run $r $side"
      $app/Contents/MacOS/bench sim > runs/p2g1_${side}_fixed_r$r.jsonl 2>/dev/null
    done
  done
  for side in control cand; do
    app=$CTRL; [[ $side == cand ]] && app=$CAND
    echo "[$(date +%T)] P2 unseen $side"
    $app/Contents/MacOS/bench sim --setups $HERE/sealed/sim_unseen_p2.json > runs/p2g1_${side}_unseen.jsonl 2>/dev/null
  done
  echo "[$(date +%T)] P2 done; P1 gate starts; load $(sysctl -n vm.loadavg)"
  $HERE/gate_p2.sh $CAND $CTRL p1g1
  echo "[$(date +%F' '%T)] chain done"
} >> $LOG 2>&1
