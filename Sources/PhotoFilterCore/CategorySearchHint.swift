import Foundation
extension FavoritePresetModel {
    public var categorySearchHintText: String {
        if let selectedCategory { return "\(selectedCategory.presetNamesText) 중에서 검색" }
        return "필터 이름으로 검색"
    }
}
