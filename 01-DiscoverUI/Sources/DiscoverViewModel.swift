import Combine
import Foundation
import MealLabCore

@MainActor
final class DiscoverViewModel: ObservableObject {
    @Published var query = ""
    let search = PassthroughSubject<Void, Never>()

    @Published private(set) var recipes: [Recipe] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private var subscriptions = Set<AnyCancellable>()

    init(catalog: any RecipeCatalog = CachedRecipeCatalog(upstream: TheMealDBClient())) {
        // Submit and retry both read the current text. Typing alone never starts a request.
        search
            .compactMap { [weak self] () -> String? in
                guard let self else { return nil }
                errorMessage = nil
                let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !term.isEmpty else {
                    recipes = []
                    return nil
                }
                isLoading = true
                return term
            }
            .flatMap { catalog.searchPublisher(named: $0) }
            .sink { [weak self] result in
                guard let self else { return }
                defer { isLoading = false }
                switch result {
                case .success(let matches):
                    recipes = matches
                case .failure(let error):
                    if !(error is CancellationError) {
                        errorMessage = "Recipes couldn't be loaded. Check your connection and try again."
                    }
                }
            }
            .store(in: &subscriptions)
    }
}
