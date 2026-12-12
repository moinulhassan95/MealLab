import MealLabCore
import SwiftUI

struct ConcurrencyView: View {
    @StateObject private var model: ConcurrencyViewModel

    init(catalog: any RecipeCatalog = TheMealDBClient()) {
        _model = StateObject(wrappedValue: ConcurrencyViewModel(catalog: catalog))
    }

    var body: some View {
        NavigationStack {
            List {
                searchSection
                weekSection
            }
            .navigationTitle("Concurrency")
        }
    }

    private var searchSection: some View {
        Section("Cancellable search") {
            TextField("Search recipes", text: $model.query)
            if model.isSearching { ProgressView() }
            ForEach(model.searchResults) { Text($0.name) }
            message(model.searchMessage)
        }
    }

    private var weekSection: some View {
        Section("Concurrent sample week") {
            Button {
                model.planWeek.send()
            } label: {
                if model.isPlanning {
                    ProgressView("Loading seven candidates…")
                } else {
                    Label("Plan a sample week", systemImage: "calendar")
                }
            }
            .disabled(model.isPlanning)

            ForEach(model.week) { meal in
                VStack(alignment: .leading, spacing: 3) {
                    Text(meal.weekday).font(.caption).foregroundStyle(.secondary)
                    Text(meal.recipe.name)
                }
            }
            message(model.planningMessage)
        }
    }

    @ViewBuilder
    private func message(_ text: String?) -> some View {
        if let text {
            Text(text).font(.footnote).foregroundStyle(.secondary)
        }
    }
}

#Preview("Fixture catalog") {
    ConcurrencyView(catalog: FixtureRecipeCatalog())
}
