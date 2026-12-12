import Combine
import MealLabCore
import XCTest
@testable import DiscoverUI

@MainActor
final class DiscoverViewModelTests: XCTestCase {
    func testOnlySubmitStartsSearchAndPublishesResultsBeforeLoadingEnds() async {
        let model = DiscoverViewModel(catalog: FixtureRecipeCatalog())
        let finished = expectation(description: "Search finished")
        var loading: [Bool] = []
        let token = model.$isLoading.dropFirst().sink { busy in
            loading.append(busy)
            if !busy {
                XCTAssertEqual(model.recipes, [.preview])
                finished.fulfill()
            }
        }
        defer { token.cancel() }

        model.query = "  CHICKEN  "
        XCTAssertTrue(loading.isEmpty)
        model.search.send()
        await fulfillment(of: [finished], timeout: 3)
        XCTAssertEqual(loading, [true, false])
        XCTAssertEqual(model.query, "  CHICKEN  ")

        model.query = "   "
        model.search.send()
        XCTAssertTrue(model.recipes.isEmpty)
        XCTAssertNil(model.errorMessage)
        XCTAssertEqual(loading, [true, false])
    }

    func testRetryWithSameTextStillWorksAfterFailure() async {
        let model = DiscoverViewModel(catalog: RetryCatalog())
        let failed = expectation(description: "Error published")
        let recovered = expectation(description: "Retry succeeded")
        let errors = model.$errorMessage.compactMap { $0 }.sink { _ in failed.fulfill() }
        let results = model.$recipes.dropFirst().sink { recipes in
            XCTAssertEqual(recipes, [.preview])
            recovered.fulfill()
        }
        defer { errors.cancel(); results.cancel() }

        model.query = "chicken"
        model.search.send()
        await fulfillment(of: [failed], timeout: 3)
        XCTAssertFalse(model.isLoading)
        model.search.send()
        await fulfillment(of: [recovered], timeout: 3)
        XCTAssertNil(model.errorMessage)
    }
}

private actor RetryCatalog: RecipeCatalog {
    private var first = true

    func searchRecipes(named query: String) throws -> [Recipe] {
        if first {
            first = false
            throw RecipeCatalogError.invalidResponse
        }
        return [.preview]
    }

    func recipe(id: String) -> Recipe? { nil }
    func randomRecipe() -> Recipe? { nil }
    func categories() -> [String] { [] }
}
