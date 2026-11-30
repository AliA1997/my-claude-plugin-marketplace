# my-lavish-axi domain model

Evaluated 2026-11-28, branch fix/ux-review-findings (from main 7e417ff). Tests: Node test runner in `test/` (`npm test`), UX check `scripts/ux-check.js`. Conventions: `docs/conventions/STANDARDS.md`, `docs/conventions/UX-RUBRIC.md`.

## Subdomains and bounded contexts
| Context | Type | Main files |
|---|---|---|
| Review Session | **Core** | `src/session-store.js`, `src/server.js` (session + ws routes), `src/lib/session-live.ts`, `src/components/session/`, `public/sdk.js` |
| Feature Workflow | Core | `src/workflow-store.js`, `src/stages.js`, `src/components/home/` |
| Error Log and Observability | Supporting | `src/error-log.js`, `src/error-store.js`, `src/vector-cache.js`, `src/claude-log.js`, `src/components/errors/`, `src/components/notifications/` |
| Identity and Access | Generic | `src/auth.js`, auth middleware and sign-in page in `src/server.js` |
| Agent Interface (CLI) | Supporting | `src/cli.js`, `src/guidance.js`, `src/claude-launcher.js`, `skills/my-lavish/SKILL.md` |
| Platform Shell | Generic | `src/app-shell.js`, `src/server-launcher.js`, `scripts/start.js`, `src/router.tsx`, `src/components/shared/`, `src/styles.css`, `install.ps1`, `install.sh` |

Relationships: Agent Interface is a customer of Review Session (HTTP API, open host service). Review Session conforms to Identity and Access. Feature Workflow wraps Review Session sessions per stage. Error Log consumes Review Session and Claude logs (published events). Platform Shell hosts all UI contexts.

## UX review findings mapped to contexts
| Change in | Findings |
|---|---|
| Review Session | 1, 11, 12, 13, 14, 22, 30, review-page low items |
| Identity and Access | 17 (sign-in page), 21, 24 |
| Error Log and Observability | 5, 9, 10, 25, 31 |
| Agent Interface (CLI) | 3, 4, 6, 7, 19, 27, 28 |
| Platform Shell | 15, 16, 18, 20, 23, 26, 32 |
| Docs (cross-cutting) | 6, 7, 8, 15, 29 |

Excluded by the user: finding 2 (the Connect Claude dialog stays unclosable until Claude is connected).

## Findings about the domain design
- `src/server.js` (about 2,500 lines) holds routes for every context; the Identity and Access and Review Session boundaries live only as functions inside it.
- Product naming differs across contexts (My AI Manager, see-plan, my-lavish-axi): no shared ubiquitous language.

## Re-evaluation after implementation (2026-11-28)
Domains edited: Review Session, Identity and Access, Agent Interface (CLI), Error Log and Observability, Platform Shell, Docs. Feature Workflow touched lightly (breadcrumb, stage snapshot). Seams wired by the orchestrator: `src/session-store.js` readable chat anchors, `helpers/data-hub.js` markAllRead, `src/data-routes.js` read-all route, `scripts/smoke.js` data-dir isolation.
