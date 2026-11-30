# QamarFlow: suggested domain design

This is a proposal only. No project code was changed. It addresses the findings in [domain-model.md](domain-model.md) and the evidence from jev below.

## Evidence from jev (2026-11-26)

| Question to jev | Result |
| --- | --- |
| Does this API handler verify the caller's identity before reading or writing data? (`app/api`) | **No file answers yes** |
| Does this file write to a collection owned by another feature? (`app/api`) | `app/api/boards/[slug]/route.ts:31` 0.96, `app/api/invite-user/route.ts:11` 0.95, `app/api/boards/[slug]/columns/[cid]/route.ts:11` 0.95, `.../columns/[cid]/cards/route.ts:41` 0.64 |
| Does this file contain business rules rather than only UI or transport? | 21 files, including UI: `app/components/board/columns/index.tsx:111` 0.95, `app/components/sub-navbar/invite-user/modal.tsx:31` 0.91, `app/components/hoc/with-register-layout.tsx:21` 0.91, `app/components/login/index.tsx:61` 0.77 |
| Where are invitation token validation and the signup flow? | `app/api/verify-token/route.ts:11` 0.92, `app/components/login/index.tsx:61` 0.77, `app/api/mail/route.ts` 0.73 |

Two facts surfaced by jev that the first pass missed:
- Invitation acceptance lives in UI code. `with-register-layout.tsx` uses a Pages Router `ctx` (`ctx.query`, `ctx.res.writeHead`) that the App Router never calls, and nothing imports it. `login/index.tsx` calls the hook `useSearchParams()` inside an async submit handler, which breaks React's hook rules.
- Membership has no single owner. Validation, existence checks and the membership write are split across 7 files.

## Target directory structure

Each bounded context gets a `domain/` folder (pure rules, no I/O), an `application/` folder (use cases), and an `infrastructure/` folder (Mongo, SendGrid). API routes and slices become thin adapters.

```text
src/
  contexts/
    board-workflow/                     # CORE
      domain/
        board.ts                        # Board aggregate root: owns columns and cards
        column.ts
        card.ts
        ordering.ts                     # pure renumbering (moved out of columns/index.tsx)
        board-access-policy.ts          # canAccessBoard(userId, board)
      application/
        move-card.ts                    # one use case = one transaction
        reorder-column.ts
        delete-board.ts                 # cascades inside the aggregate
      infrastructure/
        mongo-board-repository.ts
      index.ts                          # public API, the only file other contexts import
    membership/                         # SUPPORTING
      domain/
        invitation.ts                   # token, email, boardId, expiresAt, acceptedAt
      application/
        send-invitation.ts
        accept-invitation.ts            # replaces with-register-layout + login logic
      infrastructure/
        mongo-invitation-repository.ts
      index.ts
    identity/                           # SUPPORTING
      domain/user.ts
      application/current-user.ts       # derives the caller from the NextAuth session
      infrastructure/next-auth.ts
      index.ts
    notifications/                      # GENERIC
      email-sender.ts                   # port
      sendgrid-email-sender.ts          # anti-corruption adapter
  shared-kernel/
    ids.ts                              # BoardId, UserId branded types only
app/
  api/...                               # thin: authenticate, call a use case, map to HTTP
  signup/page.tsx                       # the route the invitation email links to
```

Rules for the boundaries:
- A context imports another context only through its `index.ts`.
- Only `board-workflow` writes `boards`, `columns` and `cards`. Membership asks it to add a member through `board-workflow/index.ts`, instead of writing `board.users` itself.
- `types/` is retired. Each context owns its types, and `shared-kernel/` holds only id types.

## Key code

### Board aggregate and access policy (board-workflow/domain)

```ts
// board.ts
import type { BoardId, UserId } from '@/shared-kernel/ids';

export type Card = { id: string; columnId: string; title: string; sequence: number; assigneeId?: UserId };
export type Column = { id: string; name: string; sequence: number };

export class Board {
  constructor(
    readonly id: BoardId,
    public name: string,
    readonly ownerId: UserId,
    private memberIds: UserId[],
    private columns: Column[],
    private cards: Card[]
  ) {}

  canBeAccessedBy(userId: UserId): boolean {
    return this.ownerId === userId || this.memberIds.includes(userId);
  }

  addMember(userId: UserId): void {
    if (this.canBeAccessedBy(userId)) throw new Error('Already a member');
    this.memberIds.push(userId);
  }

  moveCard(cardId: string, toColumnId: string, toIndex: number): Card[] {
    if (!this.columns.some(c => c.id === toColumnId)) throw new Error('Unknown column');
    this.cards = moveWithin(this.cards, cardId, toColumnId, toIndex);
    return this.cards.filter(c => c.columnId === toColumnId); // changed cards, saved in one write
  }
}
```

```ts
// ordering.ts — pure, unit-testable; replaces saveCardSequence in the component
export function moveWithin<T extends { id: string; columnId: string; sequence: number }>(
  items: T[], id: string, toColumnId: string, toIndex: number
): T[] {
  const moving = items.find(i => i.id === id);
  if (!moving) throw new Error('Unknown item');
  const rest = items.filter(i => i.id !== id);
  const target = rest.filter(i => i.columnId === toColumnId).sort((a, b) => a.sequence - b.sequence);
  target.splice(toIndex, 0, { ...moving, columnId: toColumnId });
  const renumbered = new Map(target.map((i, n) => [i.id, { ...i, sequence: n + 1 }]));
  return [...rest.filter(i => i.columnId !== toColumnId), ...renumbered.values()];
}
```

### Thin route with authentication (app/api)

```ts
// app/api/boards/[slug]/cards/[cardid]/move/route.ts
import { currentUser } from '@/contexts/identity';
import { moveCard } from '@/contexts/board-workflow';

export async function POST(req: Request, { params }: { params: { slug: string; cardid: string } }) {
  const user = await currentUser();                       // from the NextAuth session, not ?userid
  if (!user) return Response.json({ error: 'Unauthorized' }, { status: 401 });
  const { toColumnId, toIndex } = await req.json();
  const result = await moveCard({ userId: user.id, boardId: params.slug, cardId: params.cardid, toColumnId, toIndex });
  return result.ok ? Response.json(result.cards) : Response.json({ error: result.error }, { status: result.status });
}
```

```ts
// board-workflow/application/move-card.ts
export async function moveCard(cmd: { userId: UserId; boardId: BoardId; cardId: string; toColumnId: string; toIndex: number }) {
  const board = await boards.get(cmd.boardId);
  if (!board) return { ok: false, status: 404, error: 'Board not found' } as const;
  if (!board.canBeAccessedBy(cmd.userId)) return { ok: false, status: 403, error: 'Forbidden' } as const;
  const cards = board.moveCard(cmd.cardId, cmd.toColumnId, cmd.toIndex);
  await boards.saveCards(cmd.boardId, cards);              // one bulkWrite, not N PATCH calls
  return { ok: true, cards } as const;
}
```

### Invitation aggregate (membership)

```ts
// membership/domain/invitation.ts
export class Invitation {
  constructor(
    readonly token: string, readonly email: string, readonly boardId: BoardId,
    readonly invitedBy: UserId, readonly expiresAt: Date, private acceptedAt?: Date
  ) {}

  accept(byEmail: string, now = new Date()): void {
    if (this.acceptedAt) throw new Error('Invitation already used');
    if (now > this.expiresAt) throw new Error('Invitation expired');
    if (byEmail.toLowerCase() !== this.email.toLowerCase()) throw new Error('Invitation is for another email');
    this.acceptedAt = now;
  }
}
```

```ts
// membership/application/accept-invitation.ts
import { addBoardMember } from '@/contexts/board-workflow';   // through the public API only

export async function acceptInvitation(token: string, user: { id: UserId; email: string }) {
  const invitation = await invitations.byToken(token);
  if (!invitation) return { ok: false, status: 404 } as const;
  invitation.accept(user.email);
  await addBoardMember(invitation.boardId, user.id);
  await invitations.save(invitation);
  return { ok: true, boardId: invitation.boardId } as const;
}
```

`send-invitation.ts` must also check that the inviter can access the board, which closes the open relay on `/api/mail`.

### Email anti-corruption layer (notifications)

```ts
export interface EmailSender { send(to: string, subject: string, html: string): Promise<void> }
// sendgrid-email-sender.ts implements EmailSender and reads the sender address from env, not source code.
```

## Tests

Project convention: tests sit in the source folder beside the code they cover. Unit tests use Jest. E2E tests run in Google Chrome, not Chromium.

```text
src/
  contexts/
    board-workflow/
      domain/
        ordering.ts
        ordering.test.ts                # Jest unit test: pure, no DB
        board.test.ts                   # aggregate invariants: access, addMember, moveCard
      application/
        move-card.test.ts               # Jest, with an in-memory repository
    membership/
      domain/
        invitation.test.ts              # expired, reused, wrong email
  e2e/
    invite-and-move-card.e2e.ts         # Playwright in Chrome
```

```js
// jest.config.js
const nextJest = require('next/jest');
module.exports = nextJest({ dir: './' })({
  testEnvironment: 'node',
  roots: ['<rootDir>/src'],
  testMatch: ['**/*.test.ts'],
  moduleNameMapper: { '^@/(.*)$': '<rootDir>/src/$1' }
});
```

```ts
// playwright.config.ts — real Chrome via channel, not the bundled Chromium
import { defineConfig } from '@playwright/test';
export default defineConfig({
  testDir: './src/e2e',
  testMatch: '**/*.e2e.ts',
  use: { baseURL: 'http://localhost:3000', channel: 'chrome' },
  webServer: { command: 'yarn dev', url: 'http://localhost:3000', reuseExistingServer: true }
});
```

```ts
// src/contexts/board-workflow/domain/ordering.test.ts
import { moveWithin } from './ordering';

test('moving a card to the top of another column renumbers that column from 1', () => {
  const cards = [
    { id: 'a', columnId: 'todo', sequence: 1 },
    { id: 'b', columnId: 'done', sequence: 1 },
    { id: 'c', columnId: 'done', sequence: 2 }
  ];
  const done = moveWithin(cards, 'a', 'done', 0).filter(c => c.columnId === 'done');
  expect(done.sort((x, y) => x.sequence - y.sequence).map(c => c.id)).toEqual(['a', 'b', 'c']);
});
```

Suggested `package.json` scripts: `"test": "jest"`, `"test:e2e": "playwright test"`, and a `lint` script so the existing CI step can pass. Chrome must be installed on the CI runner (`npx playwright install chrome`).

The first unit tests to write are the ones that pin current bugs: ordering, invitation expiry and reuse, and `canAccessBoard`.

## Migration order (smallest risk first)

1. Add `identity/currentUser()` and an authentication check to every `app/api/boards/**` route. No schema change.
2. Extract `ordering.ts` and call it from the slices. Fix the duplicate `card/updateCardSequence` action type.
3. Add the `Invitation` record, `app/signup/page.tsx` and `accept-invitation`. Delete `with-register-layout.tsx` and the invite logic in `login/index.tsx`.
4. Route all board, column and card writes through `board-workflow`. Replace `collection.remove()` with `deleteMany()`.
5. Retire `types/` and introduce `shared-kernel/ids.ts`.
