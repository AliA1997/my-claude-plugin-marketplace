# decisions
- CORRECTION (user, 2026-11-26): Always use `/jev:jev` for locating code and decision questions. Do not skip it because the codebase is small, and do not replace it with reading every file.
- CORRECTION (user, 2026-11-26): Never edit project code. Write the suggested domain design as code snippets and a proposed directory tree in `references/<project>/suggested-design.md`. Prose-only task lists are not enough.
- QamarFlow has no `lint` script (CI runs `yarn lint`), no `docs/` folder and no project-level skills.
- QamarFlow tests (user, 2026-11-26): tests live in the source folder (`src/`), next to the code. Unit tests use Jest. E2E tests use real Google Chrome, not Chromium (Playwright `channel: 'chrome'`). No tests exist yet, so suggest them; do not create them.
- Domain content goes in `references/<project>/domain-model.md`. `references/index.md` holds links only.
- Each evaluation regenerates `references/<project>/bounded-context-relationships.svg` and `domain-change-impact.svg`.
- Project code is evaluated read-only. Proposed DDD changes are written up as separate tasks, not applied.
- A doc may cite a project file in backticks only if the file exists. Name proposed files in plain words. `check.sh` fails on any cited path that is missing.
- check.sh is per project: run with PROJECT=<name> (default QamarFlow). skillbench tests: Vitest, next to code in src/.
