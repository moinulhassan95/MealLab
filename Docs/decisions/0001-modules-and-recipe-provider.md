# Decision 0001 — Standalone learning modules and recipe provider

## Context

The project is meant to rebuild fundamentals through small apps whose source makes one concept easy to inspect. The original plan separates modules and shares a core package. The public recipe API must also be replaceable because the free TheMealDB test key is not permitted for public App Store releases under its current documentation.

## Decision

- Keep each module as an independently runnable XcodeGen app when it is implemented.
- Keep recipe models, API DTOs, mapping, provider protocols, fixture data, and cache in the shared MealLabCore Swift package.
- Start with TheMealDB's free development/education key and isolate it behind RecipeCatalog.
- Use fixtures for previews and offline development.
- Keep each concept in a module README and link all module READMEs from the project README.

## Consequences

- The user can study one module without opening the capstone app.
- Later providers can replace TheMealDB without rewriting feature views.
- Before public App Store distribution, either obtain a supporter key or select a provider whose terms permit that distribution.
- Recipe text is not trusted as authoritative allergy or nutrition data.
