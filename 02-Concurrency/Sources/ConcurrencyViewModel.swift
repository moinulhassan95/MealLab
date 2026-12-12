import Combine
import Foundation
import MealLabCore

@MainActor
final class ConcurrencyViewModel: ObservableObject {
    @Published var query = ""
    let planWeek = PassthroughSubject<Void, Never>()

    @Published private(set) var searchResults: [Recipe] = []
    @Published private(set) var isSearching = false
    @Published private(set) var searchMessage: String?

    @Published private(set) var week: [PlannedMeal] = []
    @Published private(set) var isPlanning = false
    @Published private(set) var planningMessage: String?

    private var subscriptions = Set<AnyCancellable>()

    init(catalog: any RecipeCatalog = CachedRecipeCatalog(upstream: TheMealDBClient())) {
        $query
            .removeDuplicates()
            .dropFirst()
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .map { [weak self] term in
                self?.isSearching = false
                self?.searchMessage = nil
                let request = catalog.searchPublisher(named: term)
                guard !term.isEmpty else { return request }

                // Switch immediately on every edit. Only the new request waits.
                return Just(())
                    .delay(for: .milliseconds(350), scheduler: DispatchQueue.main)
                    .handleEvents(receiveOutput: { [weak self] in self?.isSearching = true })
                    .flatMap { request }
                    .eraseToAnyPublisher()
            }
            .switchToLatest()
            .sink { [weak self] result in
                guard let self else { return }
                defer { isSearching = false }
                switch result {
                case .success(let matches):
                    searchResults = matches
                case .failure(let error):
                    if !(error is CancellationError) {
                        searchMessage = "Search couldn't finish. Try again."
                    }
                }
            }
            .store(in: &subscriptions)

        planWeek
            .flatMap(maxPublishers: .max(1)) { [weak self] in
                self?.isPlanning = true
                self?.planningMessage = nil
                return recipeRequest { try await WeekPlanner.load(from: catalog) }
            }
            .sink { [weak self] result in
                guard let self else { return }
                defer { isPlanning = false }
                switch result {
                case .success(let meals):
                    week = meals
                    if meals.count < WeekPlanner.days.count {
                        planningMessage = "The provider returned duplicate meals, so the sample week has fewer than seven unique recipes. Try again."
                    }
                case .failure(is CancellationError):
                    planningMessage = "Planning was cancelled."
                case .failure:
                    planningMessage = "The sample week couldn't be loaded."
                }
            }
            .store(in: &subscriptions)
    }
}
