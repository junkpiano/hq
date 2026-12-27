---
name: moonshot
description: "Absurdly ambitious goals for an mstack repo, run as a long series of small, gated changes against one number: make it 100x faster, delete half the codebase without breaking anything, turn every bug ever fixed into a property test, find every implicit invariant and prove it or break it. Use when the user sets a goal far bigger than one change (\"100x\", \"半分消して\", \"全部証明して\", \"moonshot\", \"攻めて\"), or asks what bold thing the repo could aim for."
---

# moonshot

Part of the mstack line (see the `mstack` skill). Aim absurdly high, then move in steps small enough
that every one is reviewed, gated and safe to keep even if the goal is never reached. A moonshot that
ends at 7x instead of 100x is a win; the wall it hit is the real finding.

## 1. Pin it down

Write `spec/moonshots/<slug>.md` and deliver it alone as a spec change; wait for the user's OK.

- **Number**: the one thing that moves, measured by a command anyone can rerun (a benchmark, a line
  count of non-test code, the bugs with a property test out of the listed bugs, the invariants checked
  out of the listed invariants). The command does not change after the baseline without the user's OK.
- **Baseline**: that command's output on the default branch now, with the list it counts (the bugs,
  the invariants) where there is one. No baseline, no moonshot.
- **Target**: the absurd one (100x, -50%, every bug, every invariant). Don't shrink it to look
  reasonable.
- **Guard**: what must not move: every Acceptance ID still passes, the public API and data formats
  stay, and no test, Acceptance check or error handling is removed to move the number. Anything that
  would cross the guard is a big change with a decision record (the `design` skill), not a step.
- **Budget**: what counts as no move (for example less than 5%, or inside the run-to-run spread), how
  long to hunt per bug or invariant, and how many merged steps before checking in with the user.
- **Scoreboard**: one line per step, merged or dropped: date, change, number before and after.

The OK covers the goal and the order of work. Each step is still sized by mstack step 0 on its own; a
step that comes out big (a new dependency such as a property-testing library, a format or API change,
a large deletion) stops for the user, and the user merges every step.

## 2. Step

The moonshot is one item of work in flight (the `roadmap` skill): it starts when the user names it or
it tops the Next list, and its steps run one after another, the next built on the last kept step (or on
the default branch), never more than one open (a second only while the first waits on CI or review and
nothing else in Next is waiting). Each step is one mstack change with the number measured before and
after in its description and its scoreboard line in the change. A step that does not move the number is
dropped; its line, marked dropped, goes in the next step's change, or in a scoreboard-only change sent
with the report when the moonshot stops.

- **Faster**: profile first, never guess. Take the top of the profile: an algorithm (O(n^2) to O(n log
  n)), I/O (batch, cache, stream), allocation, or work that need not happen at all. Measure on
  synthetic or anonymised data of production size, never on production data; ask the user when there
  is none. Several runs; a gain inside the spread is no move.
- **Smaller**: delete before rewriting. Coverage and dead-code tools (`knip`, `vulture`, `deadcode`)
  only point; read each deletion and find no use in code, config, entry points, docs or the public API
  (dynamic dispatch and production-only paths look unreached in tests). A feature goes only when the
  spec drops it: an Acceptance ID struck out by a spec change the user agreed to. Replacing a
  dependency with the standard library is a rewrite; its Acceptance tests pass before and after.
- **Every bug a property test**: list the bugs when pinning (fix commits, closed bug issues, `escaped:`
  lines in `ideas.md`). For each, write the property it broke, not the one input that showed it, as a
  property test (Hypothesis, fast-check, proptest, `testing/quick`). Prove the test is real: port it to
  the fix's parent in a scratch worktree, where it must fail. A test that passes there is rewritten or
  dropped. A bug that is no property, or whose old tree won't build, is marked so with the reason and
  leaves the count.
- **Every invariant proved or broken**: list when pinning what the code assumes and never says:
  asserts, comments ("never empty", "always sorted"), defensive checks, types wider than the values
  that flow through, state the `statechart` skill draws. State each as a property and hunt for a
  counterexample with a property test or fuzzer, within the budget. One that holds is "held within the
  budget", or "proved" only when a model checker or the type system proves it, and is then said in code
  as a type, a check or a test. A counterexample where the right behaviour is clear is a bug: a failing
  test first, then a fix down the line. Where it isn't clear, it goes to the feature's Open for the
  user. An invariant found later goes on the scoreboard as a note and does not change the Number.
  Proving one is the `formal` skill.

## 3. Stop

- Target reached → hand off with the scoreboard.
- Three steps in a row, dropped ones included, that make no move by the budget → stop.
- The check-in count of merged steps reached, or the user asks → report the scoreboard and ask
  whether to go on.

On stopping short, report the wall: what blocks the next order of magnitude (an architecture, a
dependency, a format, a feature) and what it would take to break through. A wall that needs a choice
of design becomes a proposed decision record; any other gets an `ideas.md` line. The moonshot file
stays; a later attempt re-measures the baseline first, since the default branch has moved.
