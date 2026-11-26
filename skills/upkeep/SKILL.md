---
name: upkeep
description: "Routine maintenance for an mstack repo: dependency updates, security advisories, flaky tests, dead code and stale spec items, each sent down the line as its own small change. Use when asked for maintenance, dependency or security updates, or a cleanup (\"メンテして\", \"依存を上げて\", \"脆弱性見て\"), on a schedule, or when a feature change trips over an outdated dependency or a flaky test."
---

# upkeep

Part of the mstack line (see the `mstack` skill). Left alone, these pile up until a feature trips on
them. Run it on request or on a schedule (for example the `schedule` or `loop` skill in Claude Code), one
repo at a time.

The tools for this repo are listed in the Development section of `spec/README.md`. Missing → use the
ecosystem's own and record them there in the first upkeep change.

## Look

1. **Security advisories**: `npm audit`, `cargo audit`, `pip-audit`, `govulncheck`, `osv-scanner`.
   Read whether the vulnerable path is actually reached; a reachable one goes first.
2. **Dependencies**: what is outdated (`npm outdated`, `cargo outdated`, `uv tree --outdated`,
   `go list -m -u all`), and the base images and CI actions too. Read the changelog of each major
   bump for breaking changes.
3. **Flaky tests**: tests that failed and then passed on a rerun in recent CI history.
4. **Dead code**: unused exports, files and dependencies, from the ecosystem's tool
   (`knip`, `cargo machete`, `deadcode`, `vulture`), checked by reading before removal.
5. **The spec**: Open questions without an answer and `ideas.md` lines older than three months; ask
   the user whether to keep them, sort them into a feature, or drop them to its Not doing with the
   reason.

## Act

- One change per dependency, or per group that must move together; no "update everything" change.
  The tests and CI decide, as for any change. Each is small (mstack step 0) unless it changes
  behaviour or a format, as a major bump can; then it is big and stops for the user.
- A flaky test is fixed at its cause (time, order, shared state, the network), never by a retry.
  If it cannot be fixed now, it gets an `ideas.md` line and stays visible.
- What cannot be done now goes to `ideas.md` with the date and the reason.

## Report

What was looked at with which tool, the changes sent, and what was left with why.
