import Foundation
extension FavoritePresetModel {
    public func toggleAllFavorites(in category: FilterCategory) {
        if areAllFavorites(in: category) { clearFavorites(in: category) } else { favoriteAll(in: category) }
    }
}
