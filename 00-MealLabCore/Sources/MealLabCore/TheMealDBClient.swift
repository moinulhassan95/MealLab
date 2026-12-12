import Foundation

public struct TheMealDBClient: RecipeCatalog {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func searchRecipes(named query: String) async throws -> [Recipe] {
        let response: MealsResponse = try await request("search.php", query: .init(name: "s", value: query))
        return response.meals?.map(\.recipe) ?? []
    }

    public func recipe(id: String) async throws -> Recipe? {
        let response: MealsResponse = try await request("lookup.php", query: .init(name: "i", value: id))
        return response.meals?.first?.recipe
    }

    public func randomRecipe() async throws -> Recipe? {
        let response: MealsResponse = try await request("random.php")
        return response.meals?.first?.recipe
    }

    public func categories() async throws -> [String] {
        let response: CategoriesResponse = try await request("categories.php")
        return response.categories.map(\.strCategory)
    }

    private func request<Response: Decodable>(
        _ endpoint: String,
        query: URLQueryItem? = nil
    ) async throws -> Response {
        var components = URLComponents(string: "https://www.themealdb.com/api/json/v1/1/\(endpoint)")
        if let query { components?.queryItems = [query] }
        guard let url = components?.url else { throw RecipeCatalogError.invalidURL }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch let error as URLError {
            throw RecipeCatalogError.transport(error.code)
        }
        guard let http = response as? HTTPURLResponse else {
            throw RecipeCatalogError.invalidResponse
        }
        guard (200..<300).contains(http.statusCode) else {
            throw RecipeCatalogError.httpStatus(http.statusCode)
        }

        do {
            return try JSONDecoder().decode(Response.self, from: data)
        } catch {
            throw RecipeCatalogError.decoding
        }
    }
}

private struct CategoriesResponse: Decodable {
    struct Category: Decodable {
        let strCategory: String
    }

    let categories: [Category]
}

private struct MealsResponse: Decodable {
    let meals: [MealDTO]?
}

private struct MealDTO: Decodable {
    let recipe: Recipe

    init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: MealKey.self)

        func text(_ key: String) throws -> String? {
            try fields.decodeIfPresent(String.self, forKey: MealKey(stringValue: key))
        }

        func url(_ key: String) throws -> URL? {
            guard let value = try text(key), !value.isEmpty else { return nil }
            return URL(string: value)
        }

        // The API pairs each ingredient with the measure that has the same number.
        var ingredients: [RecipeIngredient] = []
        for index in 1...20 {
            let name = try text("strIngredient\(index)")?.trimmingCharacters(in: .whitespacesAndNewlines)
            let measure = try text("strMeasure\(index)")?.trimmingCharacters(in: .whitespacesAndNewlines)
            if let name, !name.isEmpty {
                ingredients.append(RecipeIngredient(name: name, measure: measure ?? ""))
            }
        }

        recipe = try Recipe(
            id: fields.decode(String.self, forKey: MealKey(stringValue: "idMeal")),
            name: fields.decode(String.self, forKey: MealKey(stringValue: "strMeal")),
            category: text("strCategory"),
            cuisine: text("strArea"),
            imageURL: url("strMealThumb"),
            instructions: text("strInstructions"),
            ingredients: ingredients,
            sourceURL: url("strSource"),
            videoURL: url("strYoutube")
        )
    }
}

// Numbered fields such as strIngredient1 need keys we can build in a loop.
private struct MealKey: CodingKey {
    let stringValue: String
    var intValue: Int? { nil }

    init(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { return nil }
}
