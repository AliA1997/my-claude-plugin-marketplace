# state

## QamarFlow evaluation (2026-11-26, branch development, commit 0bea630)
- [x] Discovered: README, package.json, tsconfig paths, CI, husky. No docs folder, no tests, no check.sh, no evals, no project skills.
- [x] Read domain code: types/, slices/, app/api/**, util/, hooks/, components that call thunks.
- [x] Wrote references/QamarFlow/domain-model.md (subdomains, contexts, aggregates, findings, proposals).
- [x] Wrote references/QamarFlow/bounded-context-relationships.svg and domain-change-impact.svg.
- [x] Wrote references/ddd-concepts.md and linked it from references/index.md.
- [x] Wrote evals/domain-evals.md and scripts/check.sh.
- [x] Verify with scripts/check.sh: passed on attempt 2 (attempt 1 found a proposed file cited as existing and a wording mismatch, both fixed).
- [x] Test convention answered: src/, Jest unit, E2E in Chrome. Added to suggested-design.md.
- Run 2 (after user correction): used jev (3 asks, 1 find), wrote references/QamarFlow/suggested-design.md with a directory tree and code. Project still untouched.
- Not applied to project: all findings and tasks T1-T5 in domain-model.md.

## Run 3 (2026-11-27): refactor plan to Vite+React / Express / SQLite
- [x] Reused domain-model.md; grepped app/api for Mongo shapes; jev ask on card fields (found type, dateCreated, userId in slices/cards.ts).
- [x] Wrote project docs on request: docs/DOMAINS.md, docs/DATA_SCHEMA.md, docs/ARCHITECTURE.md, server/src/infrastructure/db/schema.sql (loads in sqlite3: 9 tables).
- [x] Regenerated both SVGs for the target design. Existing project source untouched.

## skillbench evaluation (2026-11-27, branch feature/account-dashboard-approval-zip, commit 38def4e)
- [x] Discovered: AGENTS.md (architecture rules), docs/, Vitest tests next to code in src/. Lovable manages badge, migrations, drizzle.
- [x] jev: 2 finds (MCP URL, editor state). Wrote references/skillbench/{domain-model.md,suggested-design.md,*.svg}; index + evals updated.
- [x] check.sh now takes PROJECT=skillbench|QamarFlow; both pass.
- [x] Re-evaluation 2026-11-27: all 9 domains edited, appended to domain-model.md; SVG title updated; check passes.

## my-lavish-axi evaluation (2026-11-28, branch fix/ux-review-findings)
- [x] Discovered docs/conventions, test/ (node test runner), no project skills.
- [x] jev: 2 finds. Wrote domain-model.md, suggested-design.md, bounded-context SVG.
- [x] domain-change-impact.svg regenerated after implementation; 6 domains edited.

## Zona evaluation (2026-11-28, branch docs/app-issues-plan, commit 56816a8)
- [x] Discovered CLAUDE.md, docs/plans, .claude/references (4 siblings), Jest tests next to code in src/.
- [x] jev: 2 asks. Wrote references/Zona/{domain-model.md,suggested-design.md,*.svg}; index, evals, check.sh updated.
- [x] domain-change-impact.svg regenerated after implementation; 6 domains edited.
