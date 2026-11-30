# DDD concepts used by this evaluator

Short definitions for the terms the evaluator uses. Sources are listed in `index.md`.

## Domain and subdomains
- **Domain**: the problem area the software serves, for example "running a Kanban board".
- **Core subdomain**: where the product's competitive advantage lives. Build it in-house, with the best modelling effort.
- **Supporting subdomain**: needed for the product but not differentiating, for example invitations or user accounts. Build it simply.
- **Generic subdomain**: a solved problem, for example email sending or auth providers. Buy or wrap it.

## Ubiquitous language
The shared vocabulary that domain experts and code both use. A term should mean the same thing in the UI, the API, the database and the types. When one concept has several names (for example `columnName`, `name`, `title`), that is drift and should be listed.

## Bounded context
An explicit boundary inside which one model and one vocabulary apply. The same word can mean different things in different contexts. Signs that a boundary is missing: one shared database, copied types, and code in one context writing another context's tables.

## Aggregate
A cluster of objects that is changed as a single unit, with one root that enforces its invariants. Other code references the root only. Signs of weak aggregates: the server does not check invariants, and clients renumber or rewrite related records themselves.

## Context map relationships
- **Shared kernel**: two or more contexts share a small model on purpose. Acceptable if the sharing is explicit and versioned.
- **Partnership**: two teams coordinate changes closely.
- **Customer / supplier**: one context serves another and its needs drive the work.
- **Conformist**: one context adopts another's model without negotiating.
- **Anti-corruption layer (ACL)**: an adapter that translates an external model into the internal one.
- **Open host service / published language**: a stable, documented API for many consumers.
- **Separate ways**: no integration.

In the evaluator's diagrams, a "shared database" with no API between contexts is treated as an accidental partnership.

## Domain events
A fact that happened in one context and is published for others to react to, for example `InvitationAccepted`. The evaluator checks whether cross-context effects happen through events, direct DB writes, or UI code.
