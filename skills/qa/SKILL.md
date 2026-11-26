---
name: qa
description: "Produce the evidence for an mstack change: run the built app the way a user does against each Acceptance ID the change covers, and keep what proves it (command and output, HTTP exchange, screenshot, recording). Use before hand-off for any change with behaviour a user can see, or when asked to QA it, try it by hand or show that it works (\"動作確認して\", \"触って確かめて\")."
---

# qa

Part of the mstack line (see the `mstack` skill). Tests show the code does what the test says; qa
shows the app does what the Acceptance list says, the way a user meets it. The hand-off is judged on
this evidence.

## Run the app

How to start the app here (command, port, test data, the accounts to use) is in the Development
section of `spec/README.md`. Missing → fill it from the repo's files; the `run` skill in Claude Code
can start most kinds of app.

## For each Acceptance ID the change covers

Do what the ID says, as a user, and keep the proof under the ID's name:

- CLI or library: the exact command and its output, trimmed to what matters.
- HTTP API: the request and the response status and body.
- Web or desktop UI: a screenshot of the result (`FEAT-4.png`), or a short recording for a flow.
  Drive the browser with the tools this session has (Chrome DevTools, Playwright, the built-in browser).

Then try what a user will try next: empty and wrong input, going back, doing it twice, the events a
state chart does not draw.

## Results

- The evidence goes with the change: in its description or thread, images attached where the forge
  allows. Not in the repo tree unless the repo keeps such files.
- A check that fails is a bug caught before hand-off: fix it as a new commit on the change, with the
  test that would have caught it, then review and gate again (mstack steps 3 and 4).
- An ID that cannot be tried here (another OS, hardware, real accounts or data) is unverified; say so
  and say what was tried instead.
