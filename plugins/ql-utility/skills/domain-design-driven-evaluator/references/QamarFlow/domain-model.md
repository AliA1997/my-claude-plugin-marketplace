# QamarFlow: domain model (DDD evaluation)

- Project: `QamarFlow` at `C:\Users\devmt\util-projects\QamarFlow`
- Branch / commit evaluated: `development` / `0bea630`
- Evaluated: 2026-11-26. Project code was read only; nothing in the project was changed.
- Diagrams: [bounded-context-relationships.svg](bounded-context-relationships.svg) (context map) and [domain-change-impact.svg](domain-change-impact.svg) (what a change affects).

## What the product does

A Trello-style Kanban app: users sign in (Google or Discord), create boards, add columns, add cards, drag cards and columns to reorder them, assign cards to board members, label cards, and invite people by email.

## Verdict

Feature folders and per-concept types exist, but the code has no enforced bounded contexts. Every context reads and writes the same MongoDB database. Business rules live mostly in client-side Redux thunks and React components. The API routes are mostly CRUD, and almost none of them check who is calling. The project has no tests and no lint script.

## Subdomains

| Subdomain | Type | Where it lives in the code |
| --- | --- | --- |
| Board workflow: boards, columns, cards, ordering, labels, assignment | **Core** | `slices/board.ts`, `slices/columns.ts`, `slices/cards.ts`, `app/components/board/`, `app/api/boards/` |
| Membership and invitations | Supporting | `app/api/mail/route.ts`, `app/api/invite-user/route.ts`, `app/api/verify-token/route.ts`, `util/invite-user.ts`, `app/components/sub-navbar/invite-user/modal.tsx` |
| Identity and access | Supporting | `app/api/auth/[...nextauth]/route.ts`, `util/is-valid-user.ts`, `hooks/withAuth.ts`, `slices/user.ts`, `slices/users.ts`, `app/api/users/[slug]/route.ts` |
| Email delivery | Generic | SendGrid, called directly from `app/api/mail/route.ts` |
| Board imagery | Generic | `util/index.ts` (`getRandomImageUrl`, picsum), `app/components/sub-navbar/unsplash-in-drawer/` (Unsplash) |
| Infrastructure and UI kit | Generic | `util/mongodb.js`, Chakra UI, `@hello-pangea/dnd`, `react-quill` |
| Templates and settings | Not built | `app/components/templates/index.tsx`, `app/components/settings/index.tsx` show "Under construction" |

## Bounded contexts (as the code behaves today)

1. **Board Workflow (Core).** Owns Board, Column, Card and Label. Board is the intended aggregate root. Columns and cards are separate collections, linked by `boardId` and `columnId`.
   - Rules the code tries to enforce: sequence ordering within a column; deleting a board cascades to its columns and cards (`app/api/boards/[slug]/route.ts` DELETE); deleting a column cascades to its cards (`app/api/boards/[slug]/columns/[cid]/route.ts` DELETE).
2. **Membership and Invitations (Supporting).** Owns the `token` collection and the `users` array on a board. The invite flow is: `mail` route writes a token and emails a link; the link goes to `/signup`; `invite-user` PATCH pushes a user id into `board.users`.
3. **Identity and Access (Supporting).** Owns the `users` collection (written on first sign-in in the NextAuth `signIn` callback), the JWT session, and cookie verification in `util/is-valid-user.ts`.
4. **Email Delivery (Generic).** A thin SendGrid wrapper inside a route. There is no anti-corruption layer.
5. **Shared Kernel (`types/`, `util/`).** Board, Column, Card and User models are copied in several files, and the copies disagree (see the ubiquitous language section).

## Aggregates (observed)

- **Board**: `_id`, `name`, `createdBy`, `users[]`, `backgroundImage`, `dateCreated`. `types/boards.ts` declares `columns?: Columns[]`, but the server never embeds columns, so that field is dead.
- **Column**: `_id`, `boardId`, `columnName`, `sequence`, `userId`, `dateCreated`, plus a denormalized `boardName`.
- **Card**: `_id`, `boardId`, `columnId`, `title`, `description`, `sequence`, `assignedTo`, optional `label`, `userId`. Also a denormalized `boardName` and `columnName`, written only by a PATCH route that no client calls.

Ids are generated on the client (`shortid`) and accepted without validation. Neither the Board nor the Column aggregate is protected by a server-side invariant check.

## Ubiquitous language drift

| Concept | Names used in the code |
| --- | --- |
| Column | `Columns` (`types/boards.ts`), `Column` (`types/columns.ts`), `columns` collection, `columnName`, `columnId`, route param `cid` |
| Card | `Cards` (`types/boards.ts`), `CardDetail` (`types/cards.ts`), `card` collection, `title` in the database but `name` in the `Cards` type |
| Card assignee | `assignedTo` is `string` in `types/cards.ts` but `User[]` in `types/boards.ts` |
| Board id | URL param `slug`, Mongo `_id`, Redux `board.board._id` |
| User id | Mongo `_id` (set to the provider's `providerAccountId`), Redux `user.id`, `userid` query param, `createdBy` |
| Member | `board.users`, `users` collection, `users` Redux slice, "invite" in routes and UI |

## Context relationships (current)

- **Board Workflow ← Identity**: member names are read from `/api/users/[slug]`. This is a sound read-only relationship.
- **Board Workflow ↔ Identity (broken)**: the boards API takes a `userid` query parameter and trusts it. There is no JWT check, so the Identity contract is bypassed.
- **Membership → Board Workflow (partnership in disguise)**: `invite-user` writes `board.users` straight into the shared `boards` collection, with no API between the two.
- **Membership → Identity**: looks up users by email, then uses `user._id`. If no user matches, `user` is `null` and `user._id` throws.
- **Membership → Email Delivery**: calls SendGrid directly. The sender address is hard-coded.
- **All contexts → Shared Kernel**: models are copied by hand into each file.
- **All contexts → MongoDB**: one shared database, which means the contexts share persistence and cannot evolve their schemas independently.

## Findings (ranked)

1. **No authorization on Board Workflow or Membership endpoints.** Any caller can read or change any board by id and list any user's boards with `?userid=`. `PATCH /api/invite-user` adds any user to any board without a token. Severity: high.
2. **Invitations do not enforce a valid token.** `mail` writes a token, but nothing checks it. `verify-token` only tests whether the token exists. Tokens never expire, are not bound to a board or an email, and their `status: 'valid'` never changes. The invite link points to `/signup`, which does not exist under `app/`. Severity: high.
3. **Open relay.** `POST /api/mail` has no authentication, so anyone can send the invitation email to any address with any `boardId`. Severity: high.
4. **Mongo driver calls that will fail at runtime.** `app/api/boards/[slug]/route.ts` DELETE calls `collection.remove()` for cards and columns. MongoDB driver v4 and later removed `Collection.remove()`, and this project uses `^6.7.0`. So board deletion probably fails on its first call. Verify by running it. Severity: high (functional).
5. **Wrong delete targets.** `app/api/boards/[slug]/columns/[cid]/cards/route.ts` DELETE is meant to remove all columns of the board, and `app/api/boards/[slug]/cards/route.ts` DELETE calls `deleteOne({ boardId })`, removing one arbitrary card while returning "All columns deleted". Neither route is called by the client. The first one's `remove()` would fail today for the same reason as finding 4, so it does no damage yet. Fix before anyone "repairs" the driver call. Severity: medium (latent).
6. **Ordering rules live in a UI component.** Renumbering `sequence` happens in `app/components/board/columns/index.tsx` (`saveCardSequence`, `saveColumnSequence`). Each drop sends N separate PATCH requests, none of them transactional, then calls `window.location.reload()`. Severity: medium.
7. **Action type collision.** `slices/columns.ts` and `slices/cards.ts` both define a thunk with the type string `card/updateCardSequence`. A column-sequence update therefore changes the card slice's status. Severity: medium.
8. **Invitation crash.** `app/api/invite-user/route.ts` runs `boardData.users.indexOf(user._id)` before checking that `user` exists. An unregistered invitee produces a 500. Severity: low.
9. **Denormalized fields.** `boardName` and `columnName` are copied onto cards, and renaming a column does not update them. Severity: low.
10. **Misc.** `slices/board.ts` calls `alert()` inside `deleteBoard`. CI runs `yarn lint` (`.github/workflows/main.yml`), but `package.json` has no `lint` script. There are no tests. `util/check-environment.ts` hard-codes the production host.

## Keep consistent now (suggestions for the current design)

- Use one set of names: Board, Column, Card, Member (Invitation), User. Do not add new `Columns`/`Cards`-style plurals in types.
- Stop writing `boardName` and `columnName` onto cards.
- Move sequence renumbering into one pure function in a new module under `util/` (not created yet), and call it from the slices instead of from the component.
- Rename the duplicate `card/updateCardSequence` action type in `slices/columns.ts`.
- Add a `lint` script so the CI step can pass.

## Suggested design

The target directory structure, aggregate code and migration order are in [suggested-design.md](suggested-design.md). It also records the jev evidence: no API handler checks identity, and invitation acceptance lives in `app/components/hoc/with-register-layout.tsx` (dead Pages Router code) and `app/components/login/index.tsx` (a hook called inside a handler).

## Proposed separate tasks (new design, not applied)

- **T1. Server-side authorization.** Derive the caller from the JWT (`util/is-valid-user.ts`) in every boards route. Add a `canAccessBoard(userId, board)` policy that checks `createdBy` or membership.
- **T2. Invitation as its own record.** Store `{ token, email, boardId, expiresAt, usedAt }`. Add the missing `/signup` route, and make `invite-user` require a valid, unexpired token.
- **T3. Board Workflow module.** Put Board, Column and Card behind one service API. Decide whether columns and cards are embedded in the Board document or stay as separate collections with explicit references. Replace the copied types in `types/` with a shared kernel or per-context types.
- **T4. Email anti-corruption layer.** Wrap SendGrid in an adapter, take the sender from config, and rate-limit `POST /api/mail`.
- **T5. Tests and lint.** Add a test runner and a `lint` script. The user has not yet said where tests should live (see the open question below).

## Change impact (what a change affects)

Drawn in [domain-change-impact.svg](domain-change-impact.svg). "Direct" means the code reads or writes the thing. "Indirect" means the effect is through a copied type or a shared database.

| Change in | Direct effect on | Indirect effect on |
| --- | --- | --- |
| Board, column or card schema (`types/boards.ts`, `types/cards.ts`, `app/api/boards/**`) | Board Workflow | Shared kernel |
| User schema or NextAuth callbacks (`app/api/auth`, `users` collection) | Identity & Access, Membership (email lookup), Board Workflow (assignee names) | |
| Invitation token schema (`app/api/mail`, `token` collection) | Membership & Invitations, Email Delivery (link in the email) | |
| Card or column ordering rule (`app/components/board/columns/index.tsx`) | Board Workflow | |
| Environment host (`util/check-environment.ts`) | Board Workflow (every slice), Membership, Identity & Access (`slices/user.ts`) | |
| MongoDB connection or driver (`util/mongodb.js`) | Every API route, so every context | Email Delivery (token writes) |

## Testing conventions

Answered by the user on 2026-11-26. Tests live in the source folder, beside the code. Unit tests use Jest, and E2E tests run in Google Chrome, not Chromium. No tests exist yet. The proposed layout is in [suggested-design.md](suggested-design.md#tests).
