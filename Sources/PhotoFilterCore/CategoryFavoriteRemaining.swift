import Foundation
extension FavoritePresetModel {
    public func favoriteRemainingCount(in category: FilterCategory) -> Int {
        category.presetCount - favoriteCount(in: category)
    }
}
