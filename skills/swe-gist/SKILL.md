---
name: swe-gist
description: >-
  Explain code changes or options with short real-code or pseudo snippets,
  each headed by a 1st-line location comment.
---

## When

- REACH for this whenever explaining a code change, a diff, or a choice between
  implementation options in chat.
- SKIP for full file dumps or new-file creation; USE Read/Edit/Write for that.

## Rules

- OPEN every snippet with a 1st-line comment giving its location: `path/to/file.ext:LINE`.
- USE the file's own comment syntax for the location line (`//`, `#`, `--`, `;`).
- FENCE with the real language tag (`` ```rs ``, `` ```py ``, `` ```nix ``) even for pseudocode.
- PREFER real code pulled from the file; FALL BACK to pseudocode only for code
  that does not exist yet.
- MARK pseudocode explicitly with `pseudo` on the location line, e.g.
  `// src/foo.ts:42 (pseudo)`.
- KEEP each snippet to the changed lines plus minimal surrounding context; DROP
  imports, boilerplate, unrelated lines. ELLIPSIS (`// ...`) where cut.
- ONE location per snippet. SPLIT multiple locations into separate blocks.
- LABEL compared choices `Option A/B/C`, each its own snippet, same location format.
- STATE intent in one line of prose above the snippet. NEVER restate the code in
  prose below it.
