---
name: formal
description: "Formal verification for mstack: prove an Acceptance ID with a Lean 4 theorem or model-check it with TLA+, gate CI on proofs with no sorry or stray axiom, and keep the model tied to the code it describes by a conformance test. Use when a spec'd property must hold for every input or every interleaving and tests can only sample it (a protocol, concurrency, retries and crashes, money arithmetic, a state machine, a parser's invariant), when asked to prove or formally verify something (\"証明して\", \"形式検証\", \"Lean で\", \"TLA+ で\"), or when reviewing a change to a model or to code that has one."
---

# formal

Part of the mstack line (see the `mstack` skill for `spec/` and Acceptance IDs). A proof says the
**model** has the property, never the code. It is worth having only while a check keeps the model and
the code the same; without that check it is a comment that went out of date.

## When

Take the cheapest check that covers the property: a type, then a property test, then a model check,
then a proof. Formal methods earn their cost where tests can only sample a space too big to cover:

- **TLA+ (TLC, or Apalache)**: behaviour over time. Interleavings of processes, retries, crashes,
  message loss, locks, leases, "eventually" (liveness). The model is small and states are bounded;
  TLC checks every reachable state within the bounds and gives a counterexample trace when one fails.
- **Lean 4**: properties of functions and data for every input, without bounds. Arithmetic (money,
  rounding, overflow), an algorithm's result, a parser or encoder round-trip, a state machine's
  invariant over sequences of any length. The model is an executable `def`, so it can be run against
  the code (below).
- **Neither**: UI, glue code, anything whose spec is "looks right" or changes every week. A property
  test (the `moonshot` skill's way) is enough there.
- A property that must hold of the code itself, not of a model, needs a verifier for the code's own
  language (Verus or Kani for Rust, Dafny, or the code written in Lean and used from it). That is a
  big change with a decision record (the `design` skill).

A new formal model is a big change in mstack's sense (a new tool in CI): it goes through the `design`
skill once per repo, then each further proof is an ordinary change.

## Layout and IDs

```
formal/
  lean-toolchain, lakefile.toml   pinned Lean version; library `Formal`, root `Formal.lean` imports all
  Formal/<Feature>.lean           the model and its theorems
  <Feature>.tla, <Feature>.cfg    TLA+ model and the TLC config with its bounds
```

- In the feature's Acceptance, a proved ID ends in `(proved)`:
  `- ORDER-3: a refund never exceeds what was paid (proved)`. Its Behaviour says which model and,
  for TLA+, the bounds (`3 workers, 2 crashes`).
- The ID with `_` for `-` names the proof: `theorem ORDER_3 : ...` at top level in Lean, or
  `ORDER_3 == ...` in the `.tla` listed under `INVARIANT` or `PROPERTY` in its `.cfg`. A docstring or
  comment above it quotes the Acceptance line.
- One ID, one theorem. Helper lemmas get ordinary names.
- `scripts/formal-gate.sh` (next to this file) checks both directions: every `(proved)` ID has its
  theorem or checked invariant, and every theorem or invariant named like an ID is `(proved)` in the
  spec, so a struck-out ID cannot keep a stale proof.

## Gate

Lean's build only warns on `sorry`, and an `axiom` compiles silently, so a green `lake build` proves
nothing. The gate looks at what each ID's theorem actually depends on:

```sh
scripts/formal-gate.sh [spec dir] [formal dir]   # defaults: spec formal
# exit 0 = every proved ID is backed, 1 = a gap (printed), 2 = usage
```

It runs `#print axioms` on every Lean ID and fails on anything beyond `propext`, `Classical.choice`
and `Quot.sound`: `sorryAx` (a `sorry` anywhere the theorem reaches), an `axiom` of the repo's own,
`native_decide`, which trusts the compiler (Lean 4.37 shows it as `<theorem>._native...`, older
versions as `Lean.ofReduceBool`). An extra axiom is allowed only by a
decision record and the `ALLOW_AXIOMS` variable naming it in CI, never in the script.

In CI, one job with the pinned toolchain (`elan` reads `lean-toolchain`; cache `formal/.lake`):

```sh
(cd formal && lake build)
scripts/formal-gate.sh
java -cp tla2tools.jar tlc2.TLC -workers auto -config formal/X.cfg formal/X.tla   # per .cfg; pin the jar and its checksum
```

TLC exits non-zero on a violated invariant, a deadlock or a failed property; keep deadlock checking on.

## Model and code

A proof is about the model. Three things keep the model honest:

- **Conformance test, in the repo's own test suite.** Lean: the model's step function is executable;
  a `lake exe` prints its result for generated inputs or event sequences, and the code's property test
  feeds the same inputs to the code and compares. TLA+: TLC's simulation mode (`-simulate`)
  writes random traces; a test replays each trace against the code and checks the state
  after every step. Either fails when code and model part. Name it after the IDs it ties
  (`ORDER_3_conforms`). A proved ID without a conformance test is listed as "model only" at hand-off.
- **Same chart.** When the feature has a `statechart`, the model's actions are the chart's arrows,
  with the same IDs. A model action with no arrow, or an arrow with no action, is a finding.
- **Change together.** A change to code a model describes reads the model; if behaviour moves, the
  model, its theorem and the conformance test move in the same change.

The statement is the part a human must check: a correct proof of the wrong statement is worthless.

- Review the theorem's statement against the Acceptance line, not the proof. The proof is checked by
  Lean.
- Guard against vacuity: hypotheses that can never hold make anything provable, and a TLA+ model that
  never takes the step satisfies every invariant about it. Next to each theorem add an `example`
  showing its hypotheses can be met; in TLA+, check that each action can fire (a temporary invariant
  saying its effect never happens, which TLC must break).
- Bounds are part of a TLA+ result: "ORDER-5 holds for 3 workers and 2 crashes", never "ORDER-5 holds".

## Hand-off and review

Evidence for a proved ID is: the theorem or invariant, the gate's pass in CI, and the conformance test,
or "model only" when there is none. Say "proved of `formal/Formal/Order.lean`", not "proved".

Review a change with a model as its own aspect, "model vs spec vs code": the statement says what the
Acceptance line says, the hypotheses can be met, the bounds are written in the spec, and the
conformance test would fail if the code's transition were broken.
