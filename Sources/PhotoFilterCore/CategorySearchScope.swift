import Foundation
extension FavoritePresetModel {
    public var searchScopeText: String {
        if let selectedCategory { return "\(selectedCategory.displayName) 안에서 검색" }
        return "전체에서 검색"
    }
}
