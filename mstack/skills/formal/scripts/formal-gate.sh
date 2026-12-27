#!/usr/bin/env bash
# formal-gate.sh [spec dir] [formal dir]
#
# Fails unless every Acceptance ID marked "(proved)" in the spec is backed by a proof, and every
# proof named like an ID is marked "(proved)":
#   - Lean:  `theorem FEAT_3` in <formal dir>/**/*.lean, depending on no axiom beyond Lean's
#            standard three (so no sorry, no axiom of the repo's own, no native_decide).
#            Needs the Lean project at <formal dir> with root module `Formal`, already built.
#   - TLA+:  `FEAT_3 ==` in a .tla and named in a .cfg (so TLC checks it). TLC itself runs in CI.
# ALLOW_AXIOMS="A B" allows more axioms, for ones a decision record accepts.
# Exit: 0 all backed, 1 a gap (printed), 2 usage.
set -euo pipefail

spec=${1:-spec} formal=${2:-formal}
[[ -d $spec && -d $formal ]] || { echo "usage: $0 [spec dir] [formal dir]" >&2; exit 2; }

id_re='[A-Z][A-Z0-9]*_[0-9]+'
proved=$(grep -rhoE '^- [A-Z][A-Z0-9]*-[0-9]+:.*\(proved\)[[:space:]]*$' "$spec" --include='*.md' |
  sed -E 's/^- ([^:]+):.*/\1/; s/-/_/' | sort -u || true)
lean=$(grep -rhE "(^|[[:space:]])theorem[[:space:]]+" "$formal" --include="*.lean" --exclude-dir=.lake |
  sed -E "s/.*theorem[[:space:]]+([^[:space:]:({]+).*/\1/" | grep -xE "$id_re" | sort -u || true)
tla=$(grep -rhoE "^$id_re[[:space:]]*==" "$formal" --include="*.tla" --exclude-dir=.lake | sed -E 's/[[:space:]]*==//' | sort -u || true)
cfg=$(cat $(find "$formal" -name '*.cfg' -not -path '*/.lake/*') /dev/null)

fail=0
gap() { echo "formal-gate: $*"; fail=1; }

for id in $proved; do
  if grep -qx "$id" <<<"$lean"; then continue; fi
  if grep -qx "$id" <<<"$tla"; then
    grep -qw "$id" <<<"$cfg" || gap "${id/_/-}: $id is in a .tla but no .cfg names it, so TLC never checks it"
    continue
  fi
  gap "${id/_/-}: marked (proved) but there is no theorem $id or TLA+ invariant $id"
done
for id in $lean $tla; do
  grep -qx "$id" <<<"$proved" || gap "$id: a proof named like ${id/_/-}, which the spec does not mark (proved)"
done

if [[ -n $lean ]]; then
  allowed=" propext Classical.choice Quot.sound ${ALLOW_AXIOMS:-} "
  dir=$(mktemp -d) check=$dir/Check.lean
  trap "rm -rf \"$dir\"" EXIT
  { echo 'import Formal'; for id in $lean; do echo "#print axioms $id"; done; } >"$check"
  out=$(cd "$formal" && lake env lean "$check" 2>&1) || { echo "$out"; gap "lean failed on the axiom check"; }
  for id in $lean; do
    line=$(grep -E "'$id' (depends on axioms|does not depend)" <<<"$out" || true)
    [[ -n $line ]] || { gap "$id: no axiom report from lean (is the theorem at top level, outside any namespace, and built?)"; continue; }
    for ax in $(sed -nE 's/.*depends on axioms: \[(.*)\].*/\1/p' <<<"$line" | tr -d ','); do
      [[ $allowed == *" $ax "* ]] || gap "$id: depends on $ax$([[ $ax == sorryAx ]] && echo ' (a sorry)')"
    done
  done
fi

n=$(wc -w <<<"$proved")
[[ $fail == 0 ]] && echo "formal-gate: $n proved IDs, all backed"
exit $fail
