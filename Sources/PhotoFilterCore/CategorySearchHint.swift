import Foundation
extension FavoritePresetModel {
    public var categorySearchHintText: String {
        if let selectedCategory {
            let names = selectedCategory.presets.prefix(3).map(\.displayName).joined(separator: ", ")
            return "\(names) 중에서 검색"
        }
        return "필터 이름으로 검색"
    }
}
