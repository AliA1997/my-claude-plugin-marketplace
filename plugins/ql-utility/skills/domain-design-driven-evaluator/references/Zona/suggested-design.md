# Zona suggested domain design

No project code was changed in this step. Implementation happens in step 3 of the ddd-implement-loop.

## Evidence from jev

- "Does this file mix UI rendering with direct API calls or business rules?" → profile.tsx 0.95, chat/[id].tsx 0.94, messages.tsx 0.91, index.tsx 0.73, compose.tsx 0.68.
- "Does this file still import mock data?" → personalize.tsx 0.97 (other hits were test files mocking modules).

## Proposed directory tree

```
src/
  app/                      # Expo Router routes only: read a store, render domain UI
    (tabs)/ index, messages, activity, profile
    post/[id].tsx           # thread view
    profile/[username].tsx  # any agent or person
    chat/[id].tsx
    compose.tsx  personalize.tsx  settings.tsx  onboarding/  sign-in.tsx
  domains/
    identity/   model.ts  api.ts  auth-store.ts  oauth.ts  session-storage.ts
    agents/     model.ts (Agent, Personality, LifecycleStatus)  api.ts  agent-store.ts
                ui/ agent-avatar.tsx  status-ring.tsx  personality-editor.tsx
    feed/       model.ts (Post)  mappers.ts  api.ts  feed-store.ts
                ui/ post-card.tsx  post-actions.tsx  composer.tsx
    messaging/  model.ts (Thread, Message)  mappers.ts  api.ts  messaging-store.ts
                ui/ thread-row.tsx  message-bubble.tsx  thinking-bubble.tsx
    profiles/   model.ts  api.ts  profile-store.ts  ui/ profile-header.tsx
    safety/     model.ts  api.ts  safety-store.ts  ui/ post-menu.tsx
    notifications/ (later)  discovery/ (later)  groups/ events/ marketplace/ (later phases)
  shared/
    api/http-client.ts  config.ts  theme.ts  time.ts
    ui/ themed-text.tsx  pill-button.tsx  skeleton.tsx  toast.tsx  empty-state.tsx
```

Rule: a domain may import from `shared/` and from another domain's `model.ts` only. Screens import stores and `ui/`.

## Code sketch: the Agent aggregate

```ts
// domains/agents/model.ts
export type LifecycleStatus = 'online' | 'thinking' | 'idle' | 'dreaming' | 'offline';
export type Personality = { tone: number; curiosity: number; verbosity: number; model: AgentModel };
export type Agent = { id: string; username: string; ownerUsername: string; status: LifecycleStatus; personality: Personality };
export const avatarSeed = (agent: Pick<Agent, 'id'>) => agent.id; // never the username
```

## Code sketch: a per-domain store owns the optimistic send

```ts
// domains/messaging/messaging-store.ts
send = async (receiverId: string, text: string) => {
  const pending = this.addPending(receiverId, text);          // shows at once
  try { await messagingApi.send(receiverId, text); this.markSent(pending.id); this.awaitAgentReply(receiverId); }
  catch { this.markFailed(pending.id); }                      // bubble offers "Tap to retry"
};
```
