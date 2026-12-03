---
name: migration
description: Use for a schema, data, API, protocol, config or dependency migration that must be reversible and safe while old and new versions run together - maps readers and writers, defines forward and rollback paths, runs expand, migrate, verify, contract, and never runs a destructive step without separate approval.
argument-hint: "<what is migrating>"
---

# Migration

## Map first
Before any edit, list:
- Every reader and writer of the thing that changes.
- The current data shape and the target shape.
- The window in which old and new versions run at the same time.
- Who owns each part.

## Plan
- A forward path and a rollback path. Both written down.
- Order: expand (add the new, keep the old), migrate, verify, contract (remove the old).
- Each step is safe while old and new code run together.
- Retries are idempotent. A partial failure is visible in logs or metrics.

## Rules
- Keep existing data.
- A destructive step (drop, delete, overwrite, contract) needs separate, explicit approval from the user. Ask in full sentences.
- Verify both the old path and the new path at each stage that needs it.
- Stop after the stage the user asked for passes. Never run a later destructive stage on your own.

## Report
The stage reached, the proof for it, the rollback command, and the next stage with what it would destroy.
