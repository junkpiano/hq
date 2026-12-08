---
name: ui
description: "UI design without the habits of generated interfaces: sketch each screen as a wireframe in the spec with every element tied to an Acceptance ID, then build it with every visual element and string helping the user see where they are, what state things are in or what to do next, or cut. Use when building or restyling a screen, page or component, when reviewing UI code or screenshots, or when asked for a wireframe, a UI design or a design pass (\"UI 作って\", \"ワイヤーフレーム\", \"画面をデザインして\", \"見た目を直して\")."
---

# ui

Part of the mstack line (see the `mstack` skill). A screen is judged like a camera move in film: it
needs a motive. Decoration, layout and copy exist to show the user where they are, what state things
are in and what to do next. Anything that does none of these is noise, however modern it looks.

Generated UI drifts toward the average of every template it has seen, toward what looks like effort at a
glance, and toward repeating the prompt to the user. The rules below push against each of those.
After the catalogue of LLM UI smells by birep:
https://gist.github.com/birep/bb865b2799d3f86d55fde62d7911afbb

## Before drawing

- Name the user, the task and the one action the screen exists for. Give that action the most weight
  and the most space; everything else is smaller and quieter.
- Take the look from the product and its medium (an existing app, its platform, the domain), not from
  a trend. A repo with a design system or tokens uses them; do not add a second one.

## Wireframe

A new screen, or a change to a screen's layout, starts as a wireframe in the feature's spec file
(`spec/features/<feature>.md`, under Behaviour): a plain-text sketch in a code block, boxes and
labels only, no colour or style. Each element is marked with the Acceptance ID it serves:

```
+--------------------------------------------+
| Orders                      [New order] F-1 |
|--------------------------------------------|
| #1042  Tanaka   ¥3,200   Shipped       F-2 |
| #1041  Sato     ¥1,100   [Retry pay]   F-3 |
+--------------------------------------------+
```

- An element that serves no Acceptance ID is cut, or the Acceptance list is missing an item: add it
  to the spec, or drop the element.
- For a big change, the wireframe goes to the user with the spec, before any code. A small change
  updates the wireframe in the same change as the code.
- One wireframe per screen, plus one per state that changes the layout (empty, error, loading only
  when they look different). States and their transitions belong to the `statechart` skill.
- In `qa`, the screenshot is compared with the wireframe: same elements, same order of weight.

## Rules

- **Motive.** Every animation, gradient, shadow, border and blur shows a state change or a hierarchy.
  "Too plain without it" is not a motive.
- **No eyebrows.** No small uppercase or monospace labels above headings (`01 — OVERVIEW`,
  `// SYSTEM STATUS`). Monospace is for code, terminal output and identifiers.
- **Badges are for exceptions.** Show a state only when it is not the default (`Disconnected`,
  `Error`, `Syncing 3 items`). Nothing pulses unless work is in flight. No `Live`, `Verified` or
  `Ready` on things that always are.
- **No leaked context.** Copy speaks about the user's task, never about the stack, the architecture,
  the brief or the prompt ("Built with …", "Processed locally in your browser", "Real services, no
  mocks"). No server states the user does not act on, and no field or enum names turned into labels.
- **Plain copy.** Literal nouns and verbs: "Assign bugs and track progress", "Open tasks". None of
  elevate, supercharge, unleash, seamless, intuitive, empower, unlock; no "not just X — it's Y". A
  hint that repeats its button goes; a disabled button keeps its action as its label, and the reason
  it is disabled is shown beside it only if it is not obvious.
- **Structure with space and type, not boxes.** Spacing, rules and type scale separate content.
  No card inside a card, no notched or tabbed cards, no grid of identical bordered cards for content
  of unequal weight.
- **Colour.** Neutrals with one accent taken from the product. No default indigo or violet
  (`#6366f1`, `#8b5cf6`), no aurora blobs, no gradient where a solid colour works.
- **No second-order trend.** Avoiding the purple template does not mean cream paper, an editorial
  serif with a mono, terracotta or sage and `//` headings. That is the next average.
- **Icons.** No emoji in headings, navigation or controls. Icons come from one set at one weight, and
  only where they make an action quicker to recognise.
- Accessibility is not decoration: contrast, focus states, labels and hit sizes stay.

## Check before hand-off

Look at the rendered screen (a screenshot, as in `qa`), not just the code, and go through the rules
above one by one. For each element that breaks one, delete it or change it; then look again. If an
element exists only to show that someone could build it, delete it.

In review, report a broken rule as a finding with the element and the rule, like any other. A rule that
keeps coming back becomes a check where it can (a lint rule on banned words or colours, a test on the
copy), as the `retro` skill says.
