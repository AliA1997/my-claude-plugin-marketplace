# skillbench — domain model (2026-11-27, branch feature/account-dashboard-approval-zip, commit 38def4e)

Source of findings: the merged review in the session scratchpad (agent-feedback.md). Located with jev (2 finds) plus grep. No project code was changed.

Project conventions: domain logic is plain TS in `src/lib` with tests next to it (Vitest); routes only render. Rules are in `AGENTS.md`. Lovable owns `supabase/migrations/`, `drizzle/` and the site badge (the badge is a Lovable project setting, not in code).

## Subdomains
| Type | Subdomain | Bounded context (code) |
|---|---|---|
| **Core** | Skill Authoring | `src/routes/skills.tsx`, `src/lib/skill/parse.ts`, `src/lib/skill/fixes.ts`, `src/components/skills/FixesPanel.tsx` |
| **Core** | Review & Grading | `src/lib/skill/rubric.ts`, `src/lib/review/model.ts`, `src/components/skills/ReviewPanel.tsx`, `src/routes/rubrics.tsx`, `src/routes/reports.tsx` |
| **Core** | Self Improvement | `src/lib/review/improvement.ts`, `src/routes/self-improvement.tsx`, `src/routes/api.improve.ts` |
| Supporting | Identity & Account | `src/components/AccountProvider.tsx`, `src/components/AppNav.tsx`, `src/routes/account.tsx`, `src/routes/reset-password.tsx` |
| Supporting | Claude Integration (MCP) | `src/routes/connections.tsx`, `src/routes/mcp.ts` |
| Supporting | Assessment & IDE | `src/lib/assessment/problems.ts`, `src/routes/assessment.tsx`, `src/routes/ide.tsx` |
| Generic | Content & Onboarding | `src/routes/index.tsx`, `src/routes/docs.tsx`, `src/lib/brand.ts` |
| Generic | Design System | `src/styles.css`, `src/components/ui/button.tsx` |
| **New, Core-adjacent** | Editor Integration (VS Code) | new top-level folder vscode-extension, consuming a shared skill-core kernel |

## Context relationships
- Skill Authoring -> Review & Grading: customer/supplier (editor asks for a grade report; Fixes are derived from the report).
- Self Improvement -> Skill Authoring: conformist; proposals must pass the unchanged-original check before applying.
- Review & Grading <-> Editor Integration: **shared kernel** (rubric, standards, security, fixes are pure TS and reusable).
- Claude Integration -> Review & Grading: open host service (read-only report-card tools).
- Identity & Account: upstream of every context that saves (published language: session + `loading`).

## Findings mapped to domains
| Change in | Finding | Severity |
|---|---|---|
| Identity & Account | Nav ignores the auth `loading` flag, shows "Sign in" to signed-in users | High |
| Identity & Account | reset-password ignores PASSWORD_RECOVERY event; display name claim unused | Med |
| Claude Integration | MCP URL hardcoded to the lovable.app host in connections and docs | High |
| Skill Authoring | Fixes panel claims "meets every rubric check" while report is null | High |
| Skill Authoring | No deep link, no unsaved indicator, no jump-to-line | Med |
| Review & Grading | ReviewPanel keyed on full file contents, manual answers reset per keystroke | High |
| Review & Grading | Rubric checks have no line ranges (blocks diagnostics in editor and VS Code) | Med |
| Self Improvement | Reject re-queues a paid run; no iteration cap; Verifier fail does not block | High |
| Assessment & IDE | Starter code contains BUG comments; no overall pass summary; IDE layout | Med |
| Content & Onboarding | Home lacks value proposition; docs page is a maintainer README | High |
| Design System | Primary orange 3.77:1 contrast; 1px focus ring; /skills overflow at 390px | High |
| Editor Integration | New: VS Code extension using the shared kernel | New |

## Proposal (separate task, not applied)
Extract the pure grading modules into a shared kernel package so web and VS Code consume one implementation. See suggested-design.md.

## Re-evaluation after the fix run (2026-11-27)
All 9 domains were edited; boundaries held (each agent stayed in its context's files).
| Change in | Edited | Notes |
|---|---|---|
| Identity & Account | yes | `src/components/AppNav.tsx` loading gate; new account helpers with tests |
| Claude Integration | yes | new `src/lib/mcp/endpoint.ts` (published language reused by Content) |
| Skill Authoring | yes | new `src/lib/skill/library.ts`; deep links, dirty state, reveal |
| Review & Grading | yes | optional line ranges in rubric and lint results (shared kernel contract) |
| Self Improvement | yes | loop state machine moved into `src/lib/review/improvement.ts` |
| Assessment & IDE | yes | giveaway comments removed; run blockers and save status in lib |
| Content & Onboarding | yes | home flow, user-facing docs |
| Design System | yes | contrast tokens, focus rings, skip link |
| Editor Integration | new | `vscode-extension/README.md`; imports the kernel modules from src via an alias (shared kernel not yet a package) |
Remaining design debt: extract the shared kernel into its own package so the extension does not reach into the web app's src folder.
