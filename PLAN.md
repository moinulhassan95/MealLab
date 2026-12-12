# MealLab — learning plan

A hands-free cooking companion built as a sequence of small, runnable iOS learning modules. Each module has its own README explaining the concept before describing the implementation. The first build phase covers the shared recipe core, discovery UI, and concurrency.

## Product

MealLab helps people find recipes, plan a week of meals, build a shopping list, and cook hands-free. It uses TheMealDB for recipe discovery, stores user planning data locally, and grows into timers, media, privacy, AI, widgets, and adaptive iPhone Duo experiences.

The working project name is **MealLab**.

## API choice

Use TheMealDB's public test key for development and educational use. Its free V1 API supports meal search, details by ID, a random meal, categories, areas, ingredients, and single-ingredient filtering. The provider documentation requires a supporter key for public App Store releases. Keep the provider behind a protocol, avoid shipping secrets, document attribution/terms, and switch providers or obtain the required key before distribution.

Recipe text is not authoritative allergen or nutrition data. A later allergen feature must conservatively check explicit ingredient data, handle missing or ambiguous ingredients as unknown, and never claim a recipe is allergy-safe solely because no keyword matched.

## Architecture and module rules

- Each numbered module is a small, independently runnable iOS app when that module is implemented.
- Module 00 is a shared Swift package imported by the runnable apps.
- Every module directory has a README. Each README states the concept, why it matters, what the app demonstrates, prerequisites, implementation map, acceptance criteria, and learning notes.
- Source code is written to make the target concept visible. Avoid abstractions that hide the lesson.
- Use SwiftUI first, Swift 6 language mode, dependency injection at app composition roots, and fixture data for previews/offline development.
- Keep iOS 26 and 27 APIs availability-gated when a module supports an earlier OS. Target the current iOS 27 SDK; do not depend on iOS 27.2-only behavior so the project remains buildable with Xcode 27.1.
- Xcode 27.2 and Swift 6.4 are available in the current workspace. The App Store download can finish independently; it is not a blocker for Phase 1.

## Phase and sprint map

There is no concept-free Sprint 0. Project creation, XcodeGen configuration, and repository setup are included in Sprint 1 as ordinary setup tasks, while Sprint 1's learning outcome is the networking/data-boundary concept.

| Sprint | Module | New concept | User-visible result | Exit criteria |
|---|---|---|---|---|
| 1 | 00 — MealLabCore | API boundaries: URLSession, async/await, Decodable DTOs, DTO-to-domain mapping, typed failures, protocols, fixtures | Searchable recipe data source usable without UI | TheMealDB responses map into stable domain recipes; fixture provider works offline; failures are distinct and actionable |
| 2 | 01 — Discover UI | SwiftUI composition and state flow: navigation, view state, search, reusable components, accessibility, adaptive layout, current system materials | Browse, search, and inspect recipes | Search/detail work with fixtures and live API; loading/empty/error states are clear; content adapts to size and text settings |
| 3 | 02 — Concurrency | Structured concurrency: task groups, actor cache, debounced/cancellable search, deduplication, task lifetime | Build a sample weekly meal plan from concurrent recipe requests | Requests are concurrent, duplicates are handled, search cancels stale work, UI state stays on the main actor |
| 4 | 03 — Data storage | SwiftData relationships, local persistence, versioned schemas, migration | Saved cookbook, persistent weekly plan, and shopping list | Data survives relaunch and a real schema migration preserves existing entries |
| 5 | 04 — Security | LocalAuthentication, Keychain access control, data protection, privacy surfaces | Face ID protected family profile | Protected fields stay gated and authorization changes/cancel paths are handled |
| 6 | 05 — Encryption | CryptoKit AES-GCM, key lifecycle, HPKE sharing, signatures; optional post-quantum comparison | Encrypted private recipe card sharing | Encryption/decryption and recipient-key boundaries are documented; no custom cryptography |
| 7 | 06 — Hands-free audio | SpeechAnalyzer, speech synthesis, audio sessions, interruption handling, async streams | Spoken steps and voice commands | Touch fallback works; speech permissions and interruptions are handled |
| 8 | 07 — Video | AVKit playback, PiP, HLS, WebKit embedding, media accessibility | Play recipe media inside cooking mode | Playback state and PiP lifecycle work; unsupported media fails gracefully |
| 9 | 08 — Timers & background | AlarmKit, Live Activity lifecycle, background URLSession, BGTaskScheduler and continued processing | Reliable recipe timers and offline recipe downloads | Exact alarms use AlarmKit where available; deferred tasks are not treated as exact timers |
| 10 | 09 — Intelligence | Foundation Models, structured output, tool calling, model capability checks, deterministic validation and evaluations | “What can I cook?” grounded in known recipes | Model output can only select catalog recipes; code validation blocks unknown or restricted ingredients |
| 11 | 10 — iPhone Duo | Responsive layout, ArrangementView, reserved regions, hinge state as input, resize/state continuity | Folded, tabletop, and book-style cooking layouts | Layout follows available regions; hinge events do not drive layout when reserved-region APIs are appropriate |
| 12 | 11 — Widgets & Live Activities | WidgetKit, App Intents, App Shortcuts, ActivityKit, shared state | Tonight's meal and active timer on system surfaces | Deep links and actions work without unsafe competing writes |
| 13 | 12 — Camera & scanning (optional) | Vision barcode/text recognition, image capture, provider data integration | Scan a product or digitize a handwritten recipe | Source terms are checked; uncertain extraction is reviewable |
| 14 | 99 — Capstone | Integration, modular boundaries, profiling, accessibility, release readiness | Complete MealLab app | Core journeys work together and limitations/availability are documented |

### Why Sprint 0 is removed

Setup is necessary but it does not add a learning concept by itself. XcodeGen, folder setup, and the initial app shell will be done inside Sprint 1. The first sprint is valuable because it teaches the API/data boundary every later module depends on.

## Module catalog

### 00 — MealLabCore
The shared Swift package: recipe domain models, TheMealDB client, API DTOs, mapper, catalog protocol, fixture catalog, typed networking errors, and actor-backed cache as the concurrency module begins.

### 01 — Discover UI
A standalone SwiftUI app for browse/search/detail. Concepts: state ownership, navigation, loading/error/empty presentation, accessibility, adaptive layout, and platform materials.

### 02 — Concurrency
A standalone app that uses task groups to fetch candidate meals for a week, deduplicates recipes, and demonstrates cancellable debounced search and actor-isolated caching. The planner is in-memory here; SwiftData persistence comes in Module 03.

### 03 — Data storage
Favorites, meal plan, shopping list, offline recipe snapshots, SwiftData relationships, versioned schemas, and migration.

### 04 — Security
Face ID/Touch ID protected family profile, Keychain access control, data protection, privacy blur, ATS, App Attest concepts, and clear threat boundaries. Certificate pinning is a stretch comparison, not a default requirement.

### 05 — Encryption
Private recipe cards encrypted at rest and, as a stretch feature, encrypted for one relative using CryptoKit HPKE. Compare a classical and post-quantum suite only through supported CryptoKit APIs; do not design a custom scheme.

### 06 — Hands-free audio
SpeechAnalyzer commands, spoken recipe steps, audio session behavior, and Now Playing integration where suitable.

### 07 — Video
Recipe video playback, PiP, HLS playback, WebKit embedding when terms and playback policies allow, and accessibility/subtitle support.

### 08 — Timers & background
AlarmKit cooking timers, Live Activity presentation, background URLSession downloads, deferrable BGTask work, and carefully scoped continued-processing work.

### 09 — Intelligence
Foundation Models for grounded recipe discovery, structured output, tool use, model/device availability, deterministic ingredient checks, and evaluation cases.

### 10 — iPhone Duo
Responsive compact/expanded cooking UI, system-reserved fold regions, optional hinge-aware affordances, and state preservation while the available layout changes.

### 11 — Widgets & Live Activities
Next-meal widget, timer Live Activity, App Intents/App Shortcuts, deep links, and extension-safe shared data access.

### 12 — Camera & scanning (optional)
Barcode lookup and handwritten-card text recognition. Open Food Facts may be evaluated after confirming its current data/API terms and limitations.

### 99 — Capstone
Assemble the modules into the full app, then document architecture, availability, app setup, and trade-offs.

## Phase 1 implementation scope

Phase 1 is the first three concept-bearing sprints:

1. **Module 00:** build the shared MealLabCore package and its README.
2. **Module 01:** build the recipe discovery app and its README.
3. **Module 02:** build the concurrency learning app and its README.
4. Create root README, XcodeGen specs, a generator script, and a progress tracker.
5. Use fixtures as well as TheMealDB so the apps can be explored without network access.

Phase 1 does not add SwiftData, security, AI, or background timer claims; those are later concepts with their own modules and READMEs.

## Per-module README contract

Every module README includes:

1. Concept in plain language and why it matters.
2. What the module will build.
3. Prerequisites and OS/API availability.
4. A concept map to the relevant source files and important types.
5. Step-by-step exercises, including one intentional failure/debug exercise where useful.
6. Acceptance criteria.
7. Testing/manual-check notes for when that module is implemented.
8. “What I learned” notes, updated after implementation.
9. Limitations, data/API policy, and safety notes when relevant.

Future modules receive their README before implementation begins; README is not deferred until after code.

## Quality gates

- Swift package and each active app can be generated and built with the selected Xcode toolchain.
- Fixtures support previews and offline exploration.
- API failures, empty results, and cancellation are represented intentionally.
- Every concept module has a README linked from the root README.
- Tests are added with the relevant module when that module is implemented; platform-only behavior is also documented for manual device checks.
- Secrets and personal data never go into source control or diagnostic logs.
