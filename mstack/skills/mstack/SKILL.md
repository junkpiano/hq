---
name: mstack
description: "Spec-driven development line for any repository: keep the app's living spec in spec/ (product overview, one file per feature with numbered acceptance criteria, an ideas inbox), fold ideas, brainstorms and issues into it, then build each change against the spec, gate it on CI and revise until it passes. Use when asked to develop, fix or add something in a repository, to start a new app from an idea, to note an idea or brainstorm for later (\"こんなことやりたい\", \"ideas に入れて\"), to sort the ideas (\"整理して\"), to write or update a spec (\"spec this\", \"スペックにして\"), to \"ラインに流して\", or to take an issue through to a merged change."
---

# mstack

A request goes down one line: **idea → spec → change → review → CI gate → qa → hand-off → deploy**; a failure at the gate
or in qa goes back through revise. The agent runs
the line; the user decides the spec of big changes and merges. Everything the line knows lives in the
repository and its forge (`spec/`, the change, its thread, CI results), never only in this
conversation, so another session can pick it up.

## Ground rules

- The user's and the repo's instructions (CLAUDE.md, AGENTS.md, CONTRIBUTING.md, notes) win over this
  skill on how changes are committed, delivered and merged. This skill fills in only what they leave open.
- Work in a throwaway `git worktree`, never in the user's checkout.
- Don't merge, push to the default branch, or write on a public issue without the user's OK in this
  conversation.
- Never claim a check that did not run. "Not built here" is a fine answer; a guess is not.
- Lessons become checks, not prose. When review, CI or the user catches a mistake of a kind that can
  happen again (a banned API, an import across a boundary, a forgotten case), the fix comes with a
  deterministic check in the same change: a lint rule, a type, a test, an import restriction, whose
  error message says the right fix. A line in AGENTS.md or CLAUDE.md only when no check can catch it.

## The spec: `spec/` in the repo

The spec says what the app is now, not what changed. Ideas, brainstorms and issues are input that
gets folded into it. Write it in the repo's language (the README's).

A repo that already keeps its requirements elsewhere, with numbered IDs (for example
`docs/features/<feature>/spec.md` with a `plan.md`), uses that instead: the spec change goes there, and no
`spec/` is created. The Development section, the Next list, `ideas.md`, `decisions/` and
`moonshots/` then live beside it.

```
spec/
  README.md     the product: what it is, for whom, principles, non-goals, the features with their
                state (planned / built), the Next list (the `roadmap` skill), and a short
                "Development" section (below)
  <feature>.md  one file per feature a user can see
  ideas.md      the inbox: one line per idea, issue or brainstorm point, with date and source
  decisions/    NNNN-<slug>.md, one per design decision of a big change (the `design` skill)
  moonshots/    <slug>.md, one per absurd goal with its number and scoreboard (the `moonshot` skill)
```

A feature file:

```markdown
# <Feature>

## Purpose      why it exists, one or two lines
## Behaviour    what the user sees and can do
## Acceptance   - FEAT-1: checkable statement   (IDs never reused; a dropped one stays, struck out)
## Not doing    what is deliberately left out, and why
## Open         questions for the user
```

- Granularity: one feature = one file, readable in a few minutes. Past that, split the feature.
- State chart: when a feature has states the user can see (an order, a job, a session, a form
  wizard), its Behaviour carries a state chart; write and review it with the `statechart`
  skill.
- Proof: when an Acceptance ID must hold for every input or every interleaving and tests can only
  sample it (a protocol, concurrency, retries and crashes, money arithmetic), it is proved of a model
  in `formal/` and marked `(proved)`; write, gate and review it with the `formal` skill.
- Wireframe: when a feature adds a screen or changes its layout, its Behaviour carries a wireframe
  with each element tied to an Acceptance ID; write it, and build and review the screen, with the
  `ui` skill.
- Acceptance IDs tie things together: tests are named after them where the language allows, and
  commit messages cite them (`Covers FEAT-4.`).
- `ideas.md` stops ideas from scattering: every issue or brainstorm point lands there first as one
  line (`- 2026-11-19 #1: kubectl from zerobrew not found`). Sorting ("整理して") moves each line into
  a feature file or to that file's Not doing with the reason. For a brainstorm, write the points
  down as lines, then sort; don't build straight from the chat.
- The "Development" section of `spec/README.md` records how this repo runs the line. Fill it from
  the repo's instructions and files the first time; ask the user only what they don't say.
  - the test command, and the checks that guard the code (linters, type check, import boundaries)
  - how to run the app locally, with its test data and accounts (for the `qa` skill)
  - how changes are delivered (pull request, patch, branch), and where CI runs
  - how it deploys (automatic on merge or by hand), how long to let it settle, and how to see and
    roll back what runs (for the `deploy` skill)
  - the maintenance tools: audit, outdated, dead code (for the `upkeep` skill)
- The spec changes only through reviewed changes, like the code.

## 0. Pick and size it

Unless the user named the work, take the top of the Next list in `spec/README.md`: the user set that
order (the `roadmap` skill), so it needs no further OK. Start it only if it fits the limit on open
changes: at most two per repo, and never two on the same feature or files unless the second is built
on top of the first (see the `roadmap` skill).

- **Small**: one obvious change, no new dependency, no new UI or data format, about 100 lines or less.
  Run the whole line without stopping.
- **Big**: anything else, and every new app. Stop after the spec change for the user's OK.

## 1. Spec

Read the code the change touches and the feature files it belongs to. Then write the spec change:
Acceptance, Behaviour, Not doing, Open. Remove the idea's line from `ideas.md`.

Call the skills a change needs before writing its spec, not only when asked: `ui` for any change a
user sees on screen (a new screen, a new layout, a new device size or orientation such as tablet
support), `statechart` for user-visible states, `store-review` before an app goes to a store or a
reviewed test track. `formal` for an Acceptance ID that tests can only sample (see Proof above).

- **Small**: the spec change goes in the same change as the code.
- **Big**: deliver the spec change alone first, with a decision record (the `design` skill) where
  how to build it is a real choice. Show the user its Acceptance, Not doing, Open and the options,
  and wait. Build once they're OK with it, as follow-up commits on the same change.
- **Repo without `spec/`**: first write `spec/` from the README and the code, as its own change. It
  describes what exists; don't invent plans in it.
- **New app**: the user creates the repo (with an initial commit). The first changes are the spec,
  then the smallest thing that runs, with its tests and CI workflow.

## 2. Build

```sh
git -C <checkout> fetch -q origin
w=$(mktemp -d) && git -C <checkout> worktree add -q -b <branch> "$w" origin/<default branch>
```

Write the change in `$w`: one logical change per commit, a test for each new Acceptance ID where the
repo has tests, and the test command from `spec/README.md` run locally if this machine can. A change
with behaviour a user can see also goes through the `qa` skill once the gate passes: it tries the
change in the running app and keeps the evidence for the hand-off. Deliver
it the repo's way (pull request by default), with a description that lists the Acceptance IDs and
what was checked where. Remove the worktree when the change is merged or dropped.

## 3. Review

Review every change with Claude only, in a fresh context that did not write it: `/code-review` in
Claude Code, or a reviewer subagent given the diff, the direct callers of what it changed and the
`spec/decisions/` records the change relies on, not the builder's conclusions. Sonnet for normal changes, Opus for ones touching auth, money,
irreversible operations, production manifests or secrets, or a public API or config format.

- Ask for 1–3 aspects (bugs, security, missing tests), not "review everything". Keep each pass to a
  few hundred lines; split a large change into interface/data-structure changes, then the rest.
- Fix only findings you can reproduce by a test or by reading the code. Re-review the same aspects
  after fixing, until no findings remain.
- A change with UI adds the `ui` skill's rules as an aspect. A release of an app that a store
  reviews (App Store, Google Play) adds the `store-review` skill as an aspect before it is submitted.
- A change to a model in `formal/`, or to code a model describes, adds the `formal` skill's
  "model vs spec vs code" as an aspect.
- No Claude quota left → wait; for an urgent fix, deliver unreviewed, say so in the thread, and
  review once quota returns.

## 4. Gate

```sh
scripts/ci-wait.sh <checkout | github:owner/repo | gitea:owner/repo> <commit>
# exit 0 = all checks passed, 1 = a check failed (prints the failed logs), 2 = no check ran, 3 = timed out
```

(`scripts/` is next to this file. Gitea needs `GITEA_URL` and a token; see the script's header.)

- The verdict is CI's exit status, not the agent's reading of the code.
- No CI for this repo → the change is **ungated**: say so, and say what was checked locally instead.
  Offer a CI workflow when the repo has tests.
- Code CI can't exercise (another OS, hardware, UI) is unverified; name it in the hand-off.

## 5. Revise

On failure, read the log, fix, review the fix, push the next version, gate again. After **3 failing versions** stop:
mark the change blocked in its thread and write what fails, what was tried, and the question for the
user. Fixing the same error a fourth time is the loop to avoid. A blocked change gets a `retro`.

## 6. Hand off

Report in a few lines: where the change is, which model reviewed it, what CI ran and what it did not,
and the evidence for each Acceptance ID it covers: the test that checks it, plus a screenshot, recording
or state chart where the behaviour is visible. The user judges the change by that evidence, not by
reading the diff; an ID without evidence is listed as unverified. Merging and closing issues are the user's
call (or done with their OK). After the merge, the `deploy` skill takes the change to where it runs:
ask the user whether to deploy, unless the deploy is automatic on merge.
A proved ID's evidence also includes the conformance test tying its model to the code (the `formal`
skill); without one it is listed as "model only".

## Learn

The line learns through the `retro` skill. Run it when a change is blocked, a bug gets past merge or
deploy, the user corrects the work, or a review finding repeats. The `metrics` skill shows from the
line's records whether it is getting better, and where it slips.
