# hq

junkpiano's agent plugins: a squad (`mstack`) and its memory (`second-brain`), each in its own directory.

| Plugin | What it does |
|--------|--------------|
| [`mstack`](mstack/) | Runs software work as a spec-driven line: spec, change, review, CI gate, qa, hand-off, deploy |
| [`second-brain`](second-brain/) | Your own notes (`SECOND_BRAIN_DIR`) as the agent's memory: look up before answering, write when asked |

## Install

In Claude Code, as plugins (skills are then `/<plugin>:<skill>`, for example `/mstack:statechart`):

```
/plugin install mstack --marketplace junkpiano/hq
/plugin install second-brain --marketplace junkpiano/hq
```

Before Claude Code 2.1.275: `/plugin marketplace add junkpiano/hq`, then
`/plugin install mstack@junkpiano`.

Updates are not automatic: run `/plugin update mstack@junkpiano`, or turn on auto-update for the
marketplace in `/plugin`.

For every coding agent at once, as plain skills:

```sh
git clone https://github.com/junkpiano/hq ~/src/hq
~/src/hq/install.sh
```

`install.sh` symlinks each `<plugin>/skills/<name>/` into the skills directory of every coding agent
it finds (Claude Code, Codex, Gemini CLI, Cursor, Copilot, opencode), so `git pull` updates them all.
Cursor can also load a plugin directory (`<plugin>/.cursor-plugin/plugin.json`). Use one way per
agent: the plugin and the symlinks together give every skill twice.

## License

MIT
