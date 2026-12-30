# Contributing to Rot

Thank you for your interest in contributing to **Rot**!

> **Note on Repository Scope:** This repository (`theneotic/rot`) hosts the public language specification (`SPEC.md`), standard library / examples, editor tooling, documentation, and prebuilt compiler releases. The compiler source code (`rotc`) is maintained privately.

---

## Ways to Contribute

1. **Standard Library Modules & Examples (`.rot`)**
   - Add or improve standalone `.rot` examples under `examples/` or reusable modules.
   - Keep examples self-contained, idiomatic, and compatible with all three compilation targets (`--native`, `--web`, and C99) where possible.
   - Avoid unnecessary external dependencies.

2. **Documentation & Language Spec**
   - Clarify language semantics, builtin signatures, or edge cases in `SPEC.md`, `README.md`, `AGENTS.md`, and `llms.txt`.
   - Fix typos, broken links, or outdated snippets.

3. **Editor Support**
   - Improve syntax highlighting, snippets, or LSP integration under `editors/`.

4. **Bug Reports & Feature Requests**
   - Open a GitHub Issue with:
     - Your `rotc --version` output
     - Your OS and target backend (`--native`, `--web`, `--html`, or C99)
     - A minimal `.rot` reproduction snippet
     - Expected vs. actual behavior (including full compiler or runtime output)

---

## Testing Your `.rot` Changes

Before opening a pull request, verify your `.rot` code with the latest `rotc.exe` release (and `rotc_self.exe` if applicable):

```powershell
# Type & safety check
rotc check examples\your_example.rot

# Native executable check
rotc build examples\your_example.rot --native --run

# Web / JS + HTML5 runner check
rotc build examples\your_example.rot --web --html --run
```

If you are using the self-hosted compiler:

```powershell
rotc_self examples\your_example.rot --out-js out.js --out-c out.c
node out.js
```

---

## Submitting a Pull Request

1. Fork the repository and create a descriptive branch (e.g., `feat/example-json-parser` or `docs/spec-match-guards`).
2. Keep pull requests focused and atomic.
3. Verify that your `.rot` examples pass `rotc check` and run cleanly without warnings or errors.
4. Include a short summary of what changed and how you tested it in your PR description.

By contributing to this repository, you agree that your contributions will be licensed under the [MIT License](./LICENSE).
