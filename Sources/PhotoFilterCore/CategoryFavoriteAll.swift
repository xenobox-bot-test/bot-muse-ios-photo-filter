import Foundation
extension FavoritePresetModel {
    public func favoriteAll(in category: FilterCategory) {
        for preset in category.presets where !isFavorite(preset) { toggle(preset) }
    }
    public func areAllFavorites(in category: FilterCategory) -> Bool {
        category.presets.allSatisfy { isFavorite($0) }
    }
}
