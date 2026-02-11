import Foundation
import Observation

@Observable
final class AppState {
    private let favoritesKey = "favorite_calculator_ids"
    private(set) var favoriteIDs: Set<String> = []

    init() {
        loadFavorites()
    }

    func isFavorite(_ id: String) -> Bool {
        favoriteIDs.contains(id)
    }

    func toggleFavorite(_ id: String) {
        if favoriteIDs.contains(id) {
            favoriteIDs.remove(id)
        } else {
            favoriteIDs.insert(id)
        }
        persistFavorites()
    }

    private func loadFavorites() {
        let stored = UserDefaults.standard.array(forKey: favoritesKey) as? [String] ?? []
        favoriteIDs = Set(stored)
    }

    private func persistFavorites() {
        UserDefaults.standard.set(Array(favoriteIDs).sorted(), forKey: favoritesKey)
    }
}
