---
name: deploy
description: "Take a merged mstack change to where it runs and prove it works there: deploy the repo's way, check the live system against the change's Acceptance IDs after letting it settle, roll back on failure. Use after a change is merged, when asked to deploy, release, roll out or ship to production (\"デプロイして\", \"リリースして\", \"本番に出して\"), or when a deploy looks broken."
---

# deploy

Part of the mstack line (see the `mstack` skill). A change is done when it works where it runs, not
when it is merged.

## Before

- How this repo deploys is in the Development section of `spec/README.md`: what ships it (automatic
  on merge or tag, a manifest bump in another repo, a script), where it runs, how to see the running
  version, how to roll back, and how long to let it settle. Missing → fill it from the repo's files
  and ask the user only what they don't say.
- Deploying needs the user's OK in this conversation. A deploy that is automatic on merge gets its OK
  with the merge, so the two points below happen before the merge is asked for, and what else the
  deploy changes is named in the hand-off; after the merge, go straight to the checks.
- Look at what else the deploy changes before running it: `docker compose up --dry-run`,
  `kubectl kustomize` / `kubectl apply --dry-run=server`, `terraform plan`. Other services restarting
  or resources being replaced: stop and ask the user before deploying.
- Know the rollback (the previous version or image tag, the revert) before deploying.

## Deploy and check

1. Deploy the repo's way. Never a hand edit on the running system that the repo does not record.
2. Confirm by the target's state, not the command's output: the running version or image tag, the
   reconciler's applied revision (Flux, Argo), the release page.
3. Check the live system against the change's Acceptance IDs: call the endpoint, run the CLI, open the
   page, read the logs. Run the checks on the machine it runs on: a check on the dev machine proves
   nothing about another OS or architecture.
4. Let it settle (the Development section's window, about 10 minutes if it names none), then look
   again: restarts, probe failures, error rate, CPU and memory, reachable from outside.

## On failure

Roll back first, investigate second: the rollback known before deploying needs no further OK; say
in the hand-off that it ran. Then run the `retro` skill (which records the failure as an `escaped:`
line): a deploy failure means a stage before it let the problem through.

## Hand off

Report: what version runs where, the evidence for each Acceptance ID from the live system, what was
watched during the settle window, and what could not be checked live.
