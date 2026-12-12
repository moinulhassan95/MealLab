# Module 01 — Search for a recipe and open it

Use the chicken recipe from [Module 00](../00-MealLabCore/README.md) to see how SwiftUI turns search results into a list and a detail screen.

## Try the sample recipe

1. Open [DiscoverUI.xcodeproj](DiscoverUI.xcodeproj) in Xcode. Keep `00-MealLabCore` beside `01-DiscoverUI` so Xcode can find the shared library.
2. Open [DiscoverView.swift](Sources/DiscoverView.swift) and start the **Fixture catalog** preview in the canvas. The recipe is built in. The photo loads separately and may show a placeholder offline.
3. Type `chicken` and press **Search** on the keyboard. Tap **Teriyaki Chicken Casserole**. You should see chicken breast (500g), soy sauce (2 tbsp), rice (1 cup) and instructions.
4. Go back and submit `rice`. You’ll see no matches because the search checks the recipe name. Clear the field to see **Find something to cook** again.

For live recipes, run the **DiscoverUI** scheme on a simulator or device with iOS 27 or later. [DiscoverApp.swift](Sources/DiscoverApp.swift) opens the screen with `TheMealDBClient`. Try a new search offline, then reconnect and tap **Try again**. You should see results or a no-results message once the request succeeds.

## Follow the search in code

**Type.** In [DiscoverView.swift](Sources/DiscoverView.swift), `@StateObject` keeps one `DiscoverViewModel` and its subscriptions alive while the screen is in use. The search field’s binding, `$model.query`, updates the text. Typing alone sends no request.

**Submit or retry.** The keyboard and **Try again** both send the same event.

```swift
model.search.send()
```

`search` is a `PassthroughSubject`. Think of it as a button press. It tells the model *when* to search. The text is already in `query`.

**Follow the subscription.** Open [DiscoverViewModel.swift](Sources/DiscoverViewModel.swift). Its `init` connects the event to the screen once. Read the chain from top to bottom.

1. `compactMap` trims `" chicken "` to `"chicken"`. Blank text clears the results and stops here.
2. `flatMap` subscribes to the catalog’s [search publisher](../00-MealLabCore/Sources/MealLabCore/RecipePublishers.swift) for each submission. While it waits, the screen shows **Searching recipes…**.
3. `sink` receives the answer and updates `recipes` or `errorMessage`. The `defer` block finishes by turning off `isLoading`.
4. `store(in:)` keeps the subscription alive for the next submission, including a retry of the same text.

**See the result.** The model is an `ObservableObject`. Its `@Published` properties tell SwiftUI when something changes. Find `searchContent` in the view to see how it picks the spinner, retry button, empty screen or recipe list.

**Tap a row.** Back in `DiscoverView.swift`, `NavigationLink` passes the whole recipe to `navigationDestination`. The `$0` in `RecipeDetailView(recipe: $0)` is the recipe you tapped. The detail screen already has the ingredients and instructions.

Try a larger text size on your simulator or device. Check that you can still read the ingredient amounts and scroll to the instructions.

## Run the tests

Select an iOS 27 simulator in Xcode and press **⌘U**. [Open the tests](Tests/DiscoverViewModelTests.swift) to follow along. They use local sample data and need no internet connection.

The tests subscribe to `$isLoading`, `$errorMessage` and `$recipes` before sending `model.search.send()`. They check the order of updates, a blank search and retrying after a failure.

## What I learned

The model keeps track of the search. SwiftUI uses those values to decide what to show. In [Module 02](../02-Concurrency/README.md), the search starts when you pause typing.
