# skillbench — suggested domain design

No project code was changed by this evaluation.

## Target directory structure
```
skillbench/
  packages/skill-core/      shared kernel: parse, rubric, standards, security, fixes (pure TS, no DOM)
    src/index.ts
  src/lib/skill/            re-exports skill-core for the web app
  vscode-extension/         Editor Integration context
    src/extension.ts        activate(): diagnostics, code actions, status bar, commands
    src/diagnostics.ts      maps rubric/lint/security results to vscode.Diagnostic
```

## Shared kernel contract
```ts
export interface CheckResult { id: string; pass: boolean; label: string; range?: { startLine: number; endLine: number } }
export function gradeSkill(markdown: string, rubric?: Rubric): { score: number; checks: CheckResult[] };
```
Adding `range` lets both the web editor (jump to line) and VS Code (diagnostics) point at text.

## Evidence from jev
- `jev find "MCP connector address"` -> connections route 0.94 (hardcoded at line 29).
- `jev find "selected skill and active file state"` -> skills route 0.96 (line 61).

## Tests
Vitest, tests next to code in `src/` (e.g. rubric.test.ts beside rubric.ts). Extension tests use @vscode/test-electron.
