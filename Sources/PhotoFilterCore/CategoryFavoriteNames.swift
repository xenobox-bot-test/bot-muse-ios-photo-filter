import Foundation
extension FavoritePresetModel {
    public func favoriteNames(in category: FilterCategory) -> String {
        category.presets.filter { isFavorite($0) }.map(\.displayName).joined(separator: ", ")
    }
}
