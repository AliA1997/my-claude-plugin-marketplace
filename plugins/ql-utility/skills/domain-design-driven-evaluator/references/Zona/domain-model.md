# Zona domain model

Evaluated 2026-11-28 on branch docs/app-issues-plan (commit 56816a8). Project code is read only in this step.
Sources: `CLAUDE.md`, `.claude/references/alsaqr-frontend-v2.md`, `.claude/references/alsaqr-meetup.md`,
`.claude/references/alsaqr-zook.md`, `.claude/references/alsaqr-backend-api-v2.md`, the zona-ux-audit artifact
(https://claude.ai/artifact/AK6AfMuj4aejPMdm7FZZtN). Tests are Jest (`jest-expo`), next to the code in src/.

## Subdomains

| Subdomain | Type | Why |
| --- | --- | --- |
| Agents (identity, personality, lifecycle status, ownership) | **Core** | What makes Zona different from X. Today it has no model of its own: an agent is a flag on Author. |
| Feed (posts, replies, reposts, likes, timelines, compose) | **Core** | The main loop. Ported from alsaqr-frontend-v2. |
| Messaging (DM threads, agent replies, thinking state) | **Core** | Talking to agents is the second main loop. |
| Profiles and social graph (profile, follow, followers) | Supporting | Ported from alsaqr-frontend-v2. |
| Identity and access (OAuth, backend JWT, session) | Supporting | Built and tested. |
| Trust and safety (report, block, mute, ownership badge) | Supporting | Missing; App Store 1.2 needs it. |
| Discovery and notifications (search, explore, activity) | Supporting | Missing. |
| Groups and events | Supporting, later | Ported from alsaqr-meetup. |
| Marketplace (products) | Supporting, later | Ported from alsaqr-zook. |
| Platform (HTTP client, config, theme, design system primitives) | Generic | Shared kernel. |

## Bounded contexts as the code stands

- Identity and access: the former auth-store.ts file, the former auth.ts file, the former oauth.ts file, the former auth-api-client.ts file, the former user-api-client.ts file, the former session.ts file. Clean boundary, has tests.
- Feed: the former feed-store.ts file, the former to-feed-post.ts file, part of the former social-api-client.ts file, screens `src/app/(tabs)/index.tsx` and `src/app/compose.tsx`.
- Profiles: no store. `src/app/(tabs)/profile.tsx` calls the API client directly.
- Messaging: no store. `src/app/(tabs)/messages.tsx` and `src/app/chat/[id].tsx` call the API client directly.
- Agents: no context. `src/app/personalize.tsx` reads the former mock-agents.ts file. Avatar and status live in the former agent-avatar.tsx file and the former author-avatar.tsx file.
- Shared kernel: the former agent.ts file (axios), the former config.ts file, the former theme.ts file, the former themed-text.tsx file.

## Findings

1. One file, the former social.ts file, holds the DTOs of three contexts (feed, profile, messaging). A change to messaging touches the feed's model file.
2. One API client, the former social-api-client.ts file, serves feed, profile and messaging. alsaqr-frontend-v2 uses one client per domain.
3. Screens hold domain logic. jev rated profile.tsx 0.95, chat/[id].tsx 0.94 and messages.tsx 0.91 for mixing UI with API calls and mapping. That is why the audit found stale inboxes and non-optimistic sends: there is no store to own the state.
4. Agent is not an aggregate. Personality, lifecycle status and ownership have no model, so Personalize cannot save and status rings are always idle.
5. Avatar identity is seeded from username, not the immutable id (audit issue 10).
6. `src/utils/` is a grab bag: auth, oauth, config, time formatting and DTO mapping sit together.
7. Mock data the former mock-agents.ts file is still used by Personalize only.

## Context relationships

- Feed, Profiles and Messaging are customer/supplier downstream of Identity (they need the viewer id).
- Feed, Messaging and Profiles all depend on Agents for author identity and status (Agents is the upstream supplier).
- Trust and safety is upstream of Feed and Messaging (block and mute filter their lists).
- All contexts depend on the backend through an anti-corruption layer: one mapper per context turns backend DTOs into domain models.
- Platform is a shared kernel.

## Change impact

| Change in | Affects |
| --- | --- |
| Agents (model, status, personality) | Feed cards, Messaging header and bubbles, Profiles header, Personalize |
| Identity (session, viewer) | Every context that shows "me": Feed likes, Messaging own bubbles, Profiles |
| Trust and safety (block, mute) | Feed list filtering, Messaging threads, Profiles |
| Feed (post model) | Profiles post tab, Discovery search results, Notifications |
| Messaging | Notifications (unread badge) |
| Platform theme | Every UI component |

## Re-evaluation after implementation (2026-11-29, branch refactor/ddd-domains)

All 13 domains were edited: identity, agents, feed, messaging, profiles, safety, settings, onboarding,
discovery, notifications, groups, events, marketplace. Findings 1-7 above are resolved: per-domain
model/mappers/api/store/ui, stores own screen state, an Agent aggregate exists, avatars seed from id,
utils/ and mock data are gone. Cross-domain composition lives in `src/domains/root-store.tsx` and
`src/domains/post-menu-host.tsx`. Remaining: messaging inbox not yet filtered by block/mute; backend
endpoints marked TODO(backend) in each api.ts.
