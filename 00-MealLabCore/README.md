# Module 00 — Where MealLabCore gets recipes

Search for `chicken` in the sample data and you get **Teriyaki Chicken Casserole**. Both apps use this library to ask for recipes and read the answers.

## Find the sample recipe

Open [Recipe.swift](Sources/MealLabCore/Recipe.swift) and find `Recipe.preview`. Its ID is `"52772"`. Each `RecipeIngredient` pairs a name with an amount, such as `"chicken breast"` and `"500g"`. A question mark in `String?` means a value can be missing (`nil`).

Run `swift build` in this folder with Swift 6.2 or later. This compiles the library, which supports iOS 26+ and macOS 13+. You can see the results on screen in the [Module 01 preview](../01-DiscoverUI/README.md).

## Follow a search

A *fixture* is sample data that gives you the same result every time. Here’s how an app asks for a recipe inside an `async throws` function.

```swift
let catalog = FixtureRecipeCatalog()
let matches = try await catalog.searchRecipes(named: "chicken")
print(matches.first?.name ?? "No matches")  // Teriyaki Chicken Casserole
```

- `await` means this function can pause while it waits for the answer. `try` means the call can fail.
- [FixtureRecipeCatalog.swift](Sources/MealLabCore/FixtureRecipeCatalog.swift) searches recipe **names** and ignores capital letters. Searching for `rice` returns an empty list (`[]`) even though rice is an ingredient.
- [RecipeCatalog.swift](Sources/MealLabCore/RecipeCatalog.swift) defines a *protocol*, a list of operations each recipe source provides. The apps use `any RecipeCatalog` to accept any source that can search, look up an ID, pick a random recipe and list categories.

## Switch to live recipes

Replace `FixtureRecipeCatalog()` in the example with `TheMealDBClient()`. Now follow `searchRecipes(named:)` in [TheMealDBClient.swift](Sources/MealLabCore/TheMealDBClient.swift).

1. `request` uses `URLSession` to ask the server for recipes and checks the reply.
2. `JSONDecoder` reads the reply as a `MealsResponse`. A `MealDTO` turns one meal into a `Recipe`. The field `strMeal` becomes the name. The loop pairs `strIngredient1` with `strMeasure1` and so on, skipping blank names.
3. A search with no matches returns `[]`. A failed connection throws a `RecipeCatalogError` so the app can offer a retry.

The live client uses TheMealDB’s test key for learning. See the project’s `PLAN.md` for distribution limits.

## How the apps get updates

A Combine *publisher* sends values to code that has subscribed to it. Both apps call `catalog.searchPublisher(named: "chicken")` from [RecipePublishers.swift](Sources/MealLabCore/RecipePublishers.swift). It uses the same `searchRecipes(named:)` you just tried.

- `Deferred` waits for a subscriber before starting work. Each subscription gets its own Swift task.
- `Future` reports one answer. The adapter sends either the recipes or an error as a `Result`. This lets the screen keep listening for another search after a failure.
- Cancelling the subscription cancels the task. If the provider answers late, the task ignores the reply.

The apps use an empty search to clear the screen immediately. Calling the fixture’s original `searchRecipes(named: "")` directly still returns all its sample recipes.

## Look up a recipe again

[CachedRecipeCatalog.swift](Sources/MealLabCore/CachedRecipeCatalog.swift) can wrap either source. It remembers recipes from searches and random picks. A later `recipe(id: "52772")` checks memory first. Searching again still calls the original source.

[MealLabCache.swift](Sources/MealLabCore/MealLabCache.swift) keeps one recipe per ID in memory. It’s an *actor*, so Swift lets only one task at a time change that collection.

## What I learned

Both catalogs return the same kind of `Recipe`. I can switch the source without changing how the app displays ingredients.
