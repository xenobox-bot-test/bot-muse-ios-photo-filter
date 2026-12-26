import Foundation
extension FavoritePresetModel {
    public func clearFavorites(in category: FilterCategory) {
        for preset in category.presets where isFavorite(preset) { toggle(preset) }
    }
}
