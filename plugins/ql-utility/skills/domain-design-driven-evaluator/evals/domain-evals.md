# Domain evaluation evals

Read by `scripts/check.sh`. Each line is one check, in one of two forms:

- `- case: <id> => <file under the skill folder> => <literal text that must appear>`
- `- absent: <id> => <file under the skill folder> => <literal text that must not appear>`

Literal text is matched with `grep -F`. Do not use `=>` inside the literal.

## Domain document covers the required findings

- case: core-subdomain => references/QamarFlow/domain-model.md => **Core**
- case: auth-bypass => references/QamarFlow/domain-model.md => no JWT check
- case: invite-without-token => references/QamarFlow/domain-model.md => adds any user to any board without a token
- case: token-unenforced => references/QamarFlow/domain-model.md => only tests whether the token exists
- case: signup-route-missing => references/QamarFlow/domain-model.md => /signup
- case: driver-remove => references/QamarFlow/domain-model.md => Collection.remove()
- case: action-type-collision => references/QamarFlow/domain-model.md => card/updateCardSequence
- case: change-table => references/QamarFlow/domain-model.md => | Change in |

## Suggested design has code, a directory tree and jev evidence

- case: design-tree => references/QamarFlow/suggested-design.md => ## Target directory structure
- case: design-code => references/QamarFlow/suggested-design.md => ```ts
- case: design-jev => references/QamarFlow/suggested-design.md => ## Evidence from jev
- case: design-not-applied => references/QamarFlow/suggested-design.md => No project code was changed

- case: tests-chrome => references/QamarFlow/suggested-design.md => channel: 'chrome'
- case: tests-jest => references/QamarFlow/suggested-design.md => jest.config.js

## Diagrams exist and show the required relationships

- case: context-map-boundary => references/QamarFlow/bounded-context-relationships.svg => writes board.users directly
- case: context-map-kernel => references/QamarFlow/bounded-context-relationships.svg => Shared kernel (types/, util/)
- case: impact-graph-title => references/QamarFlow/domain-change-impact.svg => what a change affects

## Concepts reference covers the context map vocabulary

- case: glossary-acl => references/ddd-concepts.md => Anti-corruption layer (ACL)
- case: glossary-bounded => references/ddd-concepts.md => ## Bounded context

## index.md stays a link list, not documentation

- absent: index-no-verdict => references/index.md => ## Verdict
- absent: index-no-findings => references/index.md => Findings

## skillbench
- case: sb-core => references/skillbench/domain-model.md => **Core**
- case: sb-mcp => references/skillbench/domain-model.md => MCP URL hardcoded
- case: sb-kernel => references/skillbench/domain-model.md => shared kernel
- case: sb-change-table => references/skillbench/domain-model.md => | Change in |
- case: sb-not-applied => references/skillbench/suggested-design.md => No project code was changed

## my-lavish-axi
- case: mla-core => references/my-lavish-axi/domain-model.md => **Core**
- case: mla-table => references/my-lavish-axi/domain-model.md => | Change in |
- case: mla-excluded => references/my-lavish-axi/domain-model.md => finding 2
- case: mla-design-not-applied => references/my-lavish-axi/suggested-design.md => No project code was changed
- case: mla-design-jev => references/my-lavish-axi/suggested-design.md => ## Evidence from jev

## Zona
- case: zona-core => references/Zona/domain-model.md => **Core**
- case: zona-table => references/Zona/domain-model.md => | Change in |
- case: zona-agent-aggregate => references/Zona/domain-model.md => Agent is not an aggregate
- case: zona-design-not-applied => references/Zona/suggested-design.md => No project code was changed
- case: zona-design-jev => references/Zona/suggested-design.md => ## Evidence from jev
