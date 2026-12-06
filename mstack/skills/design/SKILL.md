---
name: design
description: "Decision records for mstack: when a big change has real choices in how to build it, lay out the options, let the user pick, and keep the decision and its reasons in spec/decisions/ so later changes don't re-argue it. Use for a big change that adds a dependency, a data format, storage, a process or module boundary, or a public API; when a change would undo an earlier decision; or when asked for a design, architecture or ADR (\"設計して\", \"どう作るか決めたい\")."
---

# design

Part of the mstack line (see the `mstack` skill). The spec says *what* the app does; a decision record
says *how* it is built where that was a real choice, and why. Without it the reasons get lost and the
same question is argued again.

## When

A big change whose how has more than one sound answer: a new dependency, a data format, storage, a
boundary between processes or modules, a public API, a security model. Not for a choice any engineer
would make the same way; not for a small change.

## Write

Before proposing, read `spec/decisions/`: a change that goes against an accepted decision needs a new
record that supersedes it, not a quiet workaround.

`spec/decisions/NNNN-<slug>.md` (numbered in order, never reused), one page:

```markdown
# NNNN: <the decision, as a statement>

Status: proposed | accepted | rejected | superseded by NNNN
Spec: <the feature files and Acceptance IDs this serves>

## Context   the forces: what the change needs, the limits, what is already decided
## Options   2 to 4 real ones, including the smallest (or doing nothing); for each: how, cost,
             what it rules out later
## Decision  the option taken, in one or two lines
## Why       the reasons that decided it
## Then      what follows: what gets easier, what gets harder, what to watch
```

## In the line

- It goes in the spec change of the big change (step 1), as `proposed`, and the user picks the option
  when they OK the spec. The first build commit after their OK sets it to `accepted` with the option
  they picked; a design they turn down becomes `rejected` and stays, so it is not proposed again.
- The reviewer gets the records the change relies on; code that goes against one is a finding.
- A decision that turns out wrong is superseded by a new record; the old one keeps its text.
