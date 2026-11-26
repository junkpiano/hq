---
name: metrics
description: "Numbers for the mstack squad: from the records the line already leaves (git history, the forge's changes and CI runs, patch versions, retros, ideas.md), show how much got done, how often it was right the first time and where the user had to step in, compared with the period before. Use when asked how the line or the squad is doing, for a weekly or monthly review, or to find where the line slips (\"どれくらい回ってる\", \"振り返りの数字\")."
---

# metrics

Part of the mstack line (see the `mstack` skill). The numbers point at where the line slips; they are
not targets. A number that becomes a target gets gamed, so none is set, and a bad number leads to a
`retro`, not to a push to raise it.

## Count from the records

No extra bookkeeping: everything comes from what the line already leaves. Default period: the last 30
days, beside the 30 days before. Per repo, then in total:

| Number              | From                                                                            |
|---------------------|----------------------------------------------------------------------------------|
| Delivered           | changes merged or applied on the default branch                                  |
| Right first time    | share merged with no commit added after the first review; for patches, at `v1`   |
| CI first pass       | share whose first CI run passed                                                  |
| Review findings     | findings per change, from the review threads                                     |
| Blocked             | changes marked blocked in their thread after 3 failing versions                  |
| Escaped             | bugs found after merge or deploy: the `escaped:` lines in `ideas.md`              |
| Stepped in          | the user's review comments and commits on a change, dropped changes, retros started by a correction |
| Lead time           | median days from the `ideas.md` line (or the request) to merge                   |
| Rules learned       | `retro` changes to an app's checks or to the mstack skills                       |

Count only what the records show; a number that cannot be counted here is left out with the reason,
not estimated.

## Report

The table, then two or three lines on what moved and the likely stage behind it. Suggest a `retro` for
a number that got worse.
