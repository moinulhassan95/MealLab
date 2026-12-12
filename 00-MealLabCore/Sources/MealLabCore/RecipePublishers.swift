import Combine
import Foundation

/// Each subscription runs one operation. A failed request leaves the input stream alive.
@MainActor
public func recipeRequest<Value: Sendable>(
    _ operation: @escaping @Sendable () async throws -> Value
) -> AnyPublisher<Result<Value, Error>, Never> {
    Deferred {
        var task: Task<Void, Never>?
        return Future<Value, Error> { promise in
            task = Task { @MainActor in
                guard !Task.isCancelled else { return }
                do {
                    let value = try await operation()
                    if !Task.isCancelled { promise(.success(value)) }
                } catch {
                    if !Task.isCancelled { promise(.failure(error)) }
                }
            }
        }
        // Cancelling a Future alone doesn't stop the async work behind it.
        .handleEvents(receiveCancel: { @Sendable [task] in task?.cancel() })
    }
    .map(Result.success)
    .catch { Just(.failure($0)) }
    .eraseToAnyPublisher()
}

public extension RecipeCatalog {
    /// A blank search clears the screen without asking the provider for recipes.
    @MainActor
    func searchPublisher(named term: String) -> AnyPublisher<Result<[Recipe], Error>, Never> {
        guard !term.isEmpty else { return Just(.success([])).eraseToAnyPublisher() }
        return recipeRequest { try await self.searchRecipes(named: term) }
    }
}
