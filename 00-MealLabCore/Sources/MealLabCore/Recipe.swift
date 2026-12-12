import Foundation

public struct RecipeIngredient: Identifiable, Codable, Hashable, Sendable {
    public var id: String { "\(name.lowercased())-\(measure.lowercased())" }
    public let name: String
    public let measure: String

    public init(name: String, measure: String) {
        self.name = name
        self.measure = measure
    }
}

public struct Recipe: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let category: String?
    public let cuisine: String?
    public let imageURL: URL?
    public let instructions: String?
    public let ingredients: [RecipeIngredient]
    public let sourceURL: URL?
    public let videoURL: URL?

    public init(
        id: String,
        name: String,
        category: String? = nil,
        cuisine: String? = nil,
        imageURL: URL? = nil,
        instructions: String? = nil,
        ingredients: [RecipeIngredient] = [],
        sourceURL: URL? = nil,
        videoURL: URL? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.cuisine = cuisine
        self.imageURL = imageURL
        self.instructions = instructions
        self.ingredients = ingredients
        self.sourceURL = sourceURL
        self.videoURL = videoURL
    }

    public static let preview = Recipe(
        id: "52772",
        name: "Teriyaki Chicken Casserole",
        category: "Chicken",
        cuisine: "Japanese",
        imageURL: URL(string: "https://www.themealdb.com/images/media/meals/wvpsxx1468256321.jpg"),
        instructions: "Prepare the ingredients, cook thoroughly, and serve warm.",
        ingredients: [
            RecipeIngredient(name: "chicken breast", measure: "500g"),
            RecipeIngredient(name: "soy sauce", measure: "2 tbsp"),
            RecipeIngredient(name: "rice", measure: "1 cup")
        ]
    )
}
