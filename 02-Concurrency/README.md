# Module 02 — Search while typing and plan a week

When you change `chicken` to `rice`, a slow chicken search should never overwrite the rice results. When you plan seven meals, all seven requests can run together. This app shows how to handle both cases.

## Try both features

Open [Concurrency.xcodeproj](Concurrency.xcodeproj) in Xcode. Keep `00-MealLabCore` beside `02-Concurrency`. In [ConcurrencyView.swift](Sources/ConcurrencyView.swift), run the **Fixture catalog** preview to use the built-in sample recipe.

1. Type `chicken` and pause. **Teriyaki Chicken Casserole** appears without pressing Search.
2. Replace it with `rice`. After a short pause the result disappears. The sample contains rice, but its name doesn’t. Try typing `chicken` and immediately clearing the field. The list should stay empty.
3. Tap **Plan a sample week**. You should see **Monday** with the casserole and a message about duplicates. The [sample catalog](../00-MealLabCore/Sources/MealLabCore/FixtureRecipeCatalog.swift) picks the same recipe every time.

For live results, run the **Concurrency** scheme on a simulator or device with iOS 27 or later. [ConcurrencyApp.swift](Sources/ConcurrencyApp.swift) opens the screen with the live catalog.

## Follow the search

In [Discover](../01-DiscoverUI/README.md) you press Search. Here the text itself starts the search. The view binds the field to `$model.query`. In [ConcurrencyViewModel.swift](Sources/ConcurrencyViewModel.swift), `$query` is the publisher that sends each new value to the first subscription in `init`.

1. `removeDuplicates()` skips repeated text. `dropFirst()` skips the initial empty value when the screen opens.
2. `map` trims the text and makes a publisher for that search. Blank text clears the results immediately.
3. `switchToLatest()` cancels the previous subscription as soon as you edit the text. Only the new search waits **350 milliseconds**. Typing again restarts that wait. This is *debouncing*.
4. When the wait ends, the spinner appears and the [catalog publisher](../00-MealLabCore/Sources/MealLabCore/RecipePublishers.swift) starts its task. `sink` receives the answer and updates the `@Published` results or message. SwiftUI redraws the list.

Why put the delay inside each search? If you replace `chicken` with `rice`, the old request should stop immediately. Even if it finishes during the new 350 ms wait, its reply cannot update the screen. Results already displayed stay visible until the next answer arrives.

## Follow the planner

Tap **Plan a sample week**. The button sends `model.planWeek.send()`. The second subscription in `init` listens to that event. Its `flatMap(maxPublishers: .max(1))` allows one plan at a time. Search can continue while the plan loads.

Open [WeekPlanner.swift](Sources/WeekPlanner.swift). Inside `WeekPlanner.load(from:)`, `withThrowingTaskGroup` runs seven requests together. Each child task returns the day along with its reply.

```swift
group.addTask { [catalog] in
    (day, try await catalog.randomRecipe())
}
```

Friday may finish before Monday. The planner stores replies by day, then reads them from Monday to Sunday. The `seenIDs` set remembers which recipes it has already used. If Monday and Friday both get the casserole, only Monday keeps it.

Missing or repeated recipes leave gaps. Both cases show the same message about duplicates. If a request fails, the previous plan stays visible with an error message.

## Run the tests

Select an iOS 27 simulator in Xcode and press **⌘U**. [Open the tests](Tests/ConcurrencyViewModelTests.swift) to follow along. They use local sample data and need no internet connection.

The tests subscribe to `$searchResults`, `$week` and `$planningMessage`. They edit `query` or send `planWeek.send()` just like the view. One test holds an old reply until the new result appears, then checks that the old reply cannot replace it.

## What I learned

Combine decides which replies the screen receives. Swift tasks do the work. `@MainActor` keeps screen updates together, while the [optional cache](../00-MealLabCore/Sources/MealLabCore/MealLabCache.swift) protects its own collection of recipes. The plan lasts only in memory.
