---
name: statechart
description: "State charts for mstack feature specs: draw a feature's user-visible states as a Mermaid stateDiagram-v2 whose every arrow cites the Acceptance ID that tests it, keep chart and Acceptance list in step, and review code against the chart. Use when a spec'd feature has states (an order, a job, a session, a timer, a form wizard), when asked for a state machine chart or state diagram (\"状態遷移図\", \"ステートチャート\"), or when reviewing code that implements one."
---

# statechart

Part of the mstack line (see the `mstack` skill for `spec/` and Acceptance IDs). A feature with states
the user can see carries a state chart in its Behaviour section. Not for features without such states.

## Write

Mermaid `stateDiagram-v2`. Label each transition `event [guard] / FEAT-n` with the Acceptance ID that
checks it, so every arrow has a test and every state is reachable from `[*]`.

```mermaid
stateDiagram-v2
  [*] --> Draft: new / FORM-1
  Draft --> Submitted: submit [all fields valid] / FORM-2
  Submitted --> Draft: reject / FORM-4
  Submitted --> Done: approve / FORM-3
```

- Draw transitions the system makes on its own too (a timeout, time running out, a job finishing),
  not only the ones a user triggers.
- Events with no arrow from a state get one Acceptance ID of their own that says what happens
  (`FORM-5: any event not drawn raises an error and changes nothing`). Its test walks every
  (state, event) pair without an arrow.

## Keep in step

When the chart changes, the Acceptance list changes with it in the same change: a new arrow gets a new
ID, a removed one strikes its ID out (IDs are never reused).

## Review

Give the reviewer the chart with the diff, and ask for "chart vs code" as one aspect:

- An arrow with no code that performs it is a finding.
- A transition the code can make with no arrow is a finding; look for the implicit ones too
  (a state changed while reading a property, in a callback, on a timer).
- An arrow whose ID has no test, or whose test would still pass with the transition broken, is a
  finding.
