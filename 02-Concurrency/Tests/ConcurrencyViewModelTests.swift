import Combine
import MealLabCore
import XCTest
@testable import Concurrency

@MainActor
final class ConcurrencyViewModelTests: XCTestCase {
    
    func testRapidEditsOnlyRequestTheFinalTermAndClearImmediately() async {
        let catalog = ControlledCatalog()
        let model = ConcurrencyViewModel(catalog: catalog)
        let loaded = expectation(description: "Final search returned")
        let token = model.$searchResults.dropFirst().sink { recipes in
            XCTAssertEqual(recipes, [.preview])
            loaded.fulfill()
        }

        model.query = "ch"
        model.query = " chicken "
        await fulfillment(of: [loaded], timeout: 3)
        token.cancel()
        let queries = await catalog.queries
        XCTAssertEqual(queries, ["chicken"])

        model.query = " "
        XCTAssertTrue(model.searchResults.isEmpty)
        XCTAssertFalse(model.isSearching)
        XCTAssertNil(model.searchMessage)
    }

    func testReplacedRequestCannotOverwriteNewerResult() async {
        let started = expectation(description: "Old search started")
        let catalog = ControlledCatalog { started.fulfill() }
        let model = ConcurrencyViewModel(catalog: catalog)
        let latest = expectation(description: "New result arrived")
        let old = expectation(description: "Stale result published")
        old.isInverted = true
        let results = model.$searchResults.dropFirst().sink { recipes in
            if recipes == [.preview] { latest.fulfill() } else { old.fulfill() }
        }
        defer { results.cancel() }

        model.query = "slow"
        await fulfillment(of: [started], timeout: 3)
        XCTAssertTrue(model.isSearching)
        model.query = "chicken"
        XCTAssertFalse(model.isSearching)
        await fulfillment(of: [latest], timeout: 3)
        await catalog.finishSlowRequest()
        await fulfillment(of: [old], timeout: 0.2)
        XCTAssertEqual(model.searchResults, [.preview])
    }

    func testDuplicateRecipesKeepMondayAndFailedPlanKeepsPreviousWeek() async {
        let catalog = ControlledCatalog()
        let model = ConcurrencyViewModel(catalog: catalog)
        let planned = expectation(description: "Week published")
        let failed = expectation(description: "Planning error published")
        let week = model.$week.dropFirst().sink { meals in
            XCTAssertEqual(meals.map(\.weekday), ["Monday"])
            XCTAssertEqual(meals.map(\.recipe), [.preview])
            planned.fulfill()
        }
        let messages = model.$planningMessage.compactMap { $0 }.sink { message in
            if message == "The sample week couldn't be loaded." { failed.fulfill() }
        }
        defer { week.cancel(); messages.cancel() }

        model.planWeek.send()
        await fulfillment(of: [planned], timeout: 3)
        let count = await catalog.randomCalls
        XCTAssertEqual(count, 7)
        XCTAssertTrue(model.planningMessage?.contains("duplicate") == true)

        model.planWeek.send()
        await fulfillment(of: [failed], timeout: 3)
        XCTAssertFalse(model.isPlanning)
        XCTAssertEqual(model.week.map(\.weekday), ["Monday"])
    }
}

private actor ControlledCatalog: RecipeCatalog {
    private(set) var queries: [String] = []
    private(set) var randomCalls = 0
    private var pending: CheckedContinuation<[Recipe], Never>?

    private let onStart: @Sendable () -> Void

    init(onStart: @escaping @Sendable () -> Void = {}) {
        self.onStart = onStart
    }

    func searchRecipes(named query: String) async -> [Recipe] {
        queries.append(query)
        guard query == "slow" else { return [.preview] }
        // Deliberately ignore cancellation until the test releases the reply.
        return await withCheckedContinuation {
            pending = $0
            onStart()
        }
    }

    func finishSlowRequest() {
        pending?.resume(returning: [])
        pending = nil
    }

    func randomRecipe() throws -> Recipe? {
        randomCalls += 1
        guard randomCalls <= 7 else { throw RecipeCatalogError.invalidResponse }
        return .preview
    }

    func recipe(id: String) -> Recipe? { nil }
    func categories() -> [String] { [] }
}
