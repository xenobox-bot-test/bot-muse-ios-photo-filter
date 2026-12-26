import Foundation
extension FavoritePresetModel {
    public func favoriteProgressText(in category: FilterCategory) -> String {
        "\(category.displayName) 즐겨찾기 \(favoriteCount(in: category))/\(category.presetCount)"
    }
}
