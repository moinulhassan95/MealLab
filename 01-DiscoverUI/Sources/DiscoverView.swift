import MealLabCore
import SwiftUI

struct DiscoverView: View {
    @StateObject private var model: DiscoverViewModel

    init(catalog: any RecipeCatalog = TheMealDBClient()) {
        _model = StateObject(wrappedValue: DiscoverViewModel(catalog: catalog))
    }

    var body: some View {
        NavigationStack {
            searchContent
                .navigationTitle("Discover")
                .navigationDestination(for: Recipe.self) { RecipeDetailView(recipe: $0) }
                .searchable(text: $model.query, prompt: "Search recipes")
                .onSubmit(of: .search) { model.search.send() }
        }
    }

    @ViewBuilder
    private var searchContent: some View {
        if model.isLoading {
            ProgressView("Searching recipes…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if let error = model.errorMessage {
            ContentUnavailableView {
                Label("Couldn't load recipes", systemImage: "wifi.exclamationmark")
            } description: {
                Text(error)
            } actions: {
                Button("Try again") { model.search.send() }
            }
        } else if model.query.isEmpty {
            ContentUnavailableView(
                "Find something to cook",
                systemImage: "fork.knife",
                description: Text("Search by recipe name to get started.")
            )
        } else if model.recipes.isEmpty {
            ContentUnavailableView.search(text: model.query)
        } else {
            List(model.recipes) { recipe in
                NavigationLink(value: recipe) { RecipeRow(recipe: recipe) }
            }
            .listStyle(.plain)
        }
    }
}

private extension Recipe {
    var subtitle: String {
        [cuisine, category].compactMap { $0 }.joined(separator: " · ")
    }
}

private struct RecipeRow: View {
    let recipe: Recipe
    private let thumbnailShape = RoundedRectangle(cornerRadius: 12)

    var body: some View {
        HStack(spacing: 14) {
            AsyncImage(url: recipe.imageURL) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                thumbnailShape.fill(.quaternary).overlay { Image(systemName: "fork.knife") }
            }
            .frame(width: 82, height: 72)
            .clipShape(thumbnailShape)

            VStack(alignment: .leading, spacing: 5) {
                Text(recipe.name).font(.headline).lineLimit(2)
                Text(recipe.subtitle).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 5)
        .accessibilityElement(children: .combine)
    }
}

private struct RecipeDetailView: View {
    let recipe: Recipe

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                AsyncImage(url: recipe.imageURL) { image in
                    image.resizable().scaledToFill()
                } placeholder: {
                    Rectangle().fill(.quaternary)
                }
                .frame(height: 250)
                .clipped()

                VStack(alignment: .leading, spacing: 14) {
                    Text(recipe.name).font(.largeTitle.bold())
                    if recipe.category != nil {
                        Text(recipe.subtitle).foregroundStyle(.secondary)
                    }
                    Text("Ingredients").font(.title2.bold())
                    ForEach(recipe.ingredients) { ingredient in
                        HStack {
                            Text(ingredient.name)
                            Spacer()
                            Text(ingredient.measure).foregroundStyle(.secondary)
                        }
                    }
                    Text("Instructions").font(.title2.bold())
                    Text(recipe.instructions ?? "Instructions aren't available for this recipe.")
                        .textSelection(.enabled)
                }
                .padding(.horizontal)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("Fixture catalog") {
    DiscoverView(catalog: FixtureRecipeCatalog())
}
