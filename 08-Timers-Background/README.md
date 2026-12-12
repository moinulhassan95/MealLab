# Module 08 — Timers & background work

**Concept:** Choose the correct system mechanism for alarms, transfers, and deferrable work.

## Build
A recipe step timer using AlarmKit where supported, an ActivityKit/Live Activity presentation, background URLSession for a user-requested offline download, and a small BGTaskScheduler task for deferrable refresh.

## Concepts
Alarm authorization and lifecycle, Live Activity updates, background transfer restoration, BGTask scheduling constraints, cancellation, progress, and foreground/background state restoration.

## Exercises
Test denied alarm permission, app termination, interrupted downloads, duplicate requests, and a timer edited while active. Compare exact alert requirements with work the system may defer.

## Acceptance criteria
An alarm does not rely on a background task remaining alive. Deferrable work tolerates delay; downloads can resume or fail clearly; limitations are documented by OS.

## What I learned
_To be updated during implementation._
