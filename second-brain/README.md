# second-brain

Your own notes as the agent's memory. The agent looks things up in them before answering from general
knowledge, cites the note it used, and writes to them when you ask.

## Setup

1. Point it at your notes, an org-mode or Markdown folder (a git repo syncs across machines), as an
   absolute path: `export SECOND_BRAIN_DIR="$HOME/notes"` in your shell profile, or in Claude Code's
   `settings.json` (no `~` there): `{ "env": { "SECOND_BRAIN_DIR": "/home/you/notes" } }`.
2. Put your rules in the notes' `AGENTS.md`: the layout, the index file if you keep one, which
   folders are private, and how notes are written and tagged. The skill reads it first. If it names
   none, only folders that look personal (finance, health, journal, daily) are treated as private.
3. Optional, to have it consulted on every task: add to your global instructions (`~/.claude/CLAUDE.md`,
   `~/.codex/AGENTS.md`, ...): "At the start of every task, use the `second-brain` skill and open the
   notes relevant to the task." That puts a pull and a read of your notes in every task.

## Install

```
/plugin install second-brain --marketplace junkpiano/mstack
```

This needs Claude Code 2.1.275 or later. Other agents and older Claude Code: see the
[repository README](../README.md).
