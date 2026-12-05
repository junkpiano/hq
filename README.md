# mstack

Agent skills that run software work as a line: **idea → spec → change → review → CI gate → qa →
hand-off → deploy**. The agent runs the line; you decide the spec of big changes and merge. Everything
the line knows lives in the repository (`spec/`, the change, its thread, CI results), so another
session can pick it up.

| Skill | What it does |
|-------|--------------|
| `mstack` | The line itself: living spec in `spec/`, build each change against it, review, CI gate, revise, hand off |
| `statechart` | Mermaid state charts in feature specs, each arrow tied to the Acceptance ID that tests it |
| `qa` | Try the change in the running app and keep the evidence per Acceptance ID |
| `deploy` | Take a merged change to where it runs, check it live, roll back on failure |
| `retro` | When the line lets a problem through, fix the cause with a check or a skill rule |
| `design` | Decision records for big changes in `spec/decisions/` |
| `roadmap` | The Next list and a limit on work in flight |
| `upkeep` | Dependencies, security advisories, flaky tests, dead code |
| `moonshot` | Absurd goals (100x faster, half the code, every bug a property test) as a series of small gated steps |
| `metrics` | Numbers from the line's own records, never used as targets |

## Install

In Claude Code, as a plugin (skills are then `/mstack:<name>`, for example `/mstack:statechart`):

```
/plugin install mstack --marketplace junkpiano/mstack
```

Before Claude Code 2.1.275: `/plugin marketplace add junkpiano/mstack`, then `/plugin install mstack@mstack`.
Updates follow the repo's commits but are not automatic: run `/plugin update mstack@mstack`, or turn on
auto-update for the marketplace in `/plugin`.

For every coding agent at once, as plain skills:

```sh
git clone https://github.com/junkpiano/mstack ~/src/mstack
~/src/mstack/install.sh
```

`install.sh` symlinks each `skills/<name>/` into the skills directory of every coding agent it finds
(Claude Code, Codex, Gemini CLI, Cursor, Copilot, opencode), so `git pull` updates them all. Cursor can
also load the repo as a plugin (`.cursor-plugin/plugin.json`). Use one way per agent: the plugin and
the symlinks together give every skill twice.

## License

MIT
