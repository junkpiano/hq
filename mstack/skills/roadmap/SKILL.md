---
name: roadmap
description: "Planning for mstack: propose what to build next from the ideas inbox and the planned features, keep the order in the spec's Next list, and keep the work in flight small enough for the user to review. Use when asked what to do next or what is in flight (\"次なにやる\", \"今なにが動いてる\", \"what's next\"), after sorting the ideas, or before starting a change while others are still open."
---

# roadmap

Part of the mstack line (see the `mstack` skill). The agent proposes; the user sets the order.

## Next

`spec/README.md` keeps a short **Next** list: at most five items, in order, each one line with why it
is there (the value to the user, what it unblocks, the risk it removes) and a link to its feature
file or `ideas.md` line. It changes through reviewed changes like the rest of the spec.

To propose a new order, read `ideas.md`, the planned features and their Open questions, and what is
in flight, then suggest the list with the reason for each move. Prefer:

1. what unblocks other work or the user;
2. small changes that finish something already started;
3. the risk you'd regret later (data loss, security, a format that is hard to change);
4. then new features.

The user OKs the order before it goes in.

## In flight

Open changes waiting for the user are the line's bottleneck: start new work only when it fits.

- Per repo, at most two open changes, and never two that touch the same feature or files: the second
  waits, or is built on top of the first (its worktree branches from the first change's branch). A big
  change's spec and its build commits count as one change.
- Asked what is in flight → list the open changes per repo with where each waits: on the user
  (review, merge, an Open question), on CI, blocked (with its `retro`), or on deploy.
- A change with no commit, review or reply for two weeks is either finished, split or dropped: ask
  the user which.
