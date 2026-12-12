---
name: retro
description: "Retrospective for the mstack squad: when the line lets a problem through, find the stage that missed it and change a check or a skill so it cannot happen the same way again. Use when a change is blocked after 3 failing CI versions, a bug is found after merge or deploy, the user corrects the agent or redoes its work, the same review finding comes up a second time, when following any skill in this repo went wrong in ordinary work (a rule wrong, outdated or missing, the user repeating an instruction, a skill not used when it should have been), or when asked for a retro or 振り返り (\"振り返って\", \"なんで漏れた\")."
---

# retro

Part of the mstack line (see the `mstack` skill). The line improves the app's repo with checks; this
skill improves the line itself. One retro per incident, while the facts are fresh. Between
incidents, the skills keep themselves current from ordinary work (below), the way notes are corrected
when they no longer match what is observed.

## Between incidents

While following any skill from this repo (mstack's, `ui`, `store-review`, `second-brain`), notice when:

- the user corrects what the skill made you do, or tells you the same thing a second time;
- a rule turned out wrong, outdated or missing for the case at hand (what you observed beats what the
  skill says);
- a skill was not used when it should have been, because its description did not match the request.

Then, at the end of the task and without waiting to be asked, fix the skill: one rule worded as what
to do, replacing or sharpening an existing rule before adding one; a description that did not match
gets the user's words added. The case is the reason in the commit message, not text in the skill, and
it is worded without private details (project names, data, people): this repo may be public. Deliver
it the way this repo takes changes (its instructions, or the user's notes), tell the user in one line
what changed and why, and never apply it yourself where the user reviews changes. A one-off that would
not have helped any other task is left alone.

## 1. Facts

Write two lines: what was expected, what happened. Link the change, the CI run, the user's words.
No blame, no guesses about intent.

## 2. Where it slipped

Find the first stage that could have caught it, and why it did not:

| Stage  | Typical miss                                                                 |
|--------|-------------------------------------------------------------------------------|
| spec   | no Acceptance ID for the case; the user's intent was not asked (Open)          |
| build  | the case was not tested; the test passed with the behaviour broken             |
| review | the aspect was not asked for; the reviewer did not see the callers             |
| gate   | CI does not run that check, OS or path                                         |
| deploy | not checked live, or not watched long enough                                   |
| hand-off | evidence missing or misread                                                  |

## 3. Fix the cause

Pick the first that holds:

1. **A check in the app's repo** (lint rule, type, test, CI job) catches it next time → add it, as a
   change down the mstack line. This is the usual answer.
2. **The line itself** missed it in a way any repo would → change the mstack skill that owns that
   stage: one rule, worded as what to do, with the incident as the reason in the commit message.
   Deliver it to the mstack repo the way its instructions say, or ask the user how they take changes
   there.
3. **A one-off** that no check or rule would have caught → say so and stop. Not every incident earns
   a rule; a skill that grows a rule per incident stops being read.

A rule added to a skill replaces or sharpens an existing one where it can; check the skill does not
already say it.

## 4. Report

Three lines: what happened, where it slipped, what changed (link the commit or change), or why
nothing did. Post it in the thread of the change it is about. A bug found after merge or deploy has
no open thread: it gets a line in `spec/ideas.md` starting `escaped:`, with the report.
