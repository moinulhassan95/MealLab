# Module 09 — Intelligence

**Concept:** Use a language model as a constrained interface to known recipe data, with deterministic validation outside the model.

## Build
“What can I cook?” accepts ingredients/time preferences and suggests recipes already returned by the catalog. Foundation Models is used when available; ordinary search remains the fallback.

## Concepts
Model availability, guided/structured generation, tools, prompt versioning, grounding to known IDs, privacy, evaluation, and deterministic policy enforcement.

## Safety design
The model never decides whether food is safe for an allergy. Code checks explicit recipe ingredients against user restrictions and treats missing or ambiguous ingredient data as unknown. Do not present a false “allergen-safe” guarantee from TheMealDB text.

## Exercises
Feed the validator fabricated IDs, missing ingredients, aliases, and a model response that contradicts restrictions. Add repeatable evaluation examples and compare behavior with model unavailable.

## Acceptance criteria
Every recommendation resolves to a real catalog recipe. A deterministic post-generation check can reject it. The user can use the feature without an eligible model/device.

## Run and check

Open `Intelligence.xcodeproj` in Xcode with the iOS 27 SDK. The app uses the sibling MealLabCore package.

Search for rice with 30 minutes available. Both rice dishes qualify. Exclude soya and only tomato rice remains. Set 15 minutes and neither qualifies.

Dish.catalog is a small offline menu with example times because TheMealDB lacks reliable durations. Query.suggestions sends only candidate IDs and times to Foundation Models. Turn ranking off to compare ordinary matching. Unknown IDs and duplicates are discarded and each returned dish goes through matches again.

Try adding an empty ingredient list or an unfamiliar ingredient. Both are rejected. The alias list is intentionally small. This filter cannot establish allergy safety.
