# mstack

Agent skills that run software work as a line: **idea → spec → change → review → CI gate → qa →
hand-off → deploy**. The agent runs the line; you decide the spec of big changes and merge. Everything
the line knows lives in the repository (`spec/`, the change, its thread, CI results), so another
session can pick it up.

| Skill | What it does |
|-------|--------------|
| `mstack` | The line itself: living spec in `spec/`, build each change against it, review, CI gate, revise, hand off |
| `statechart` | Mermaid state charts in feature specs, each arrow tied to the Acceptance ID that tests it |
| `formal` | Prove an Acceptance ID in Lean 4 or model-check it in TLA+, gate CI on no `sorry` or stray axiom, tie the model to the code by a conformance test |
| `qa` | Try the change in the running app and keep the evidence per Acceptance ID |
| `ui` | UI design without the habits of generated interfaces: wireframes tied to Acceptance IDs, every element and string needs a motive |
| `deploy` | Take a merged change to where it runs, check it live, roll back on failure |
| `retro` | When the line lets a problem through, fix the cause with a check or a skill rule |
| `design` | Decision records for big changes in `spec/decisions/` |
| `roadmap` | The Next list and a limit on work in flight |
| `upkeep` | Dependencies, security advisories, flaky tests, dead code |
| `moonshot` | Absurd goals (100x faster, half the code, every bug a property test) as a series of small gated steps |
| `metrics` | Numbers from the line's own records, never used as targets |
| `store-review` | Check an app against App Store or Google Play review rules before release, citing the rule |
| `testflight` | Get an iOS app uploading to TestFlight from CI: App ID, profile and secrets through APIs, the signing configuration and the job |

## Install

```
/plugin install mstack --marketplace junkpiano/hq
```

Other agents and older Claude Code: see the [repository README](../README.md).
