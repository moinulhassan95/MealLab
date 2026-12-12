# MealLab

A hands-free cooking companion used to relearn modern iOS engineering one concept at a time.

## Start here

1. Read [PLAN.md](PLAN.md) for the product scope and sprint/concept map.
2. Read a module README before opening its code. Each module has its own learning guide.
3. Start with [Module 00 — MealLabCore](00-MealLabCore/README.md), then [Module 01 — Discover UI](01-DiscoverUI/README.md), then [Module 02 — Concurrency](02-Concurrency/README.md).

## Phase 1

Phase 1 teaches three concepts: API boundaries and async networking; SwiftUI composition and state; structured concurrency and cancellation. Setup is part of Sprint 1, not a separate concept-free sprint.

XcodeGen project specs are provided for the two active apps. Generate them with:

    ./scripts/generate-all.sh

TheMealDB provides a free test key for learning. Its documentation requires a supporter key for public App Store distribution. See the API section in PLAN.md before distributing.

## Module guides

- [00 — MealLabCore](00-MealLabCore/README.md)
- [01 — Discover UI](01-DiscoverUI/README.md)
- [02 — Concurrency](02-Concurrency/README.md)
- [03 — Data storage](03-DataStorage/README.md)
- [04 — Security](04-Security/README.md)
- [05 — Encryption](05-Encryption/README.md)
- [06 — Hands-free audio](06-HandsFreeAudio/README.md)
- [07 — Video](07-Video/README.md)
- [08 — Timers & background](08-Timers-Background/README.md)
- [09 — Intelligence](09-Intelligence/README.md)
- [10 — iPhone Duo](10-iPhoneDuo/README.md)
- [11 — Widgets & Live Activities](11-Widgets-LiveActivities/README.md)
- [12 — Camera & scanning (optional)](12-Camera-Scanning/README.md)
- [99 — Capstone](99-Capstone/README.md)

## Progress

| Sprint | Module | Concept | Status |
|---|---|---|---|
| 1 | 00 | API boundary and networking | Implemented; core builds for iOS and macOS |
| 2 | 01 | SwiftUI and UI state | Initial app/project generated; source type-checks for iOS |
| 3 | 02 | Structured concurrency | Initial app/project generated; source type-checks for iOS |
| 4–14 | 03–99 | See PLAN.md | Planned |

The active app projects have not yet been run in Simulator. The current managed build environment reports an older CoreSimulator service than the installed Xcode 27.2. The source and projects are ready for opening in Xcode after the simulator components are available.
