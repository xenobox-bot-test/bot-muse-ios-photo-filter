import Foundation
extension FavoritePresetModel {
    public func toggleAllFavoritesTitle(in category: FilterCategory) -> String {
        areAllFavorites(in: category) ? "\(category.displayName) 즐겨찾기 모두 해제" : "\(category.displayName) 모두 즐겨찾기"
    }
}
