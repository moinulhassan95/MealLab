# Module 03 — Data storage

**Concept:** Persist domain data locally, model relationships, and evolve a schema without losing user data.

## Build
Favorites, offline recipe snapshots, weekly meal entries, and a shopping list backed by SwiftData. Use AppStorage only for simple preferences such as measurement units; keep relational app data in the model store.

## Concepts
SwiftData models and relationships; uniqueness and indexes where justified; query/fetch behavior; versioned schemas and migration stages; file locations and data backup policy; offline-first repository design.

## Exercises
Add servings and meal slots after the initial schema; write and run a migration that preserves existing plan items. Compare Application Support and Caches for recipe images.

## Acceptance criteria
Saved data survives relaunch, offline snapshots open without network, and the migration is documented with its before/after model shape.

## What I learned
_To be updated during implementation._
