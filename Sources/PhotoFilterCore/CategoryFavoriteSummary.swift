import Foundation
extension FavoritePresetModel {
    public var categoryFavoriteSummaryText: String {
        FilterCategory.allCases.map { "\($0.displayName) \(favoriteCount(in: $0))개" }.joined(separator: ", ")
    }
}
