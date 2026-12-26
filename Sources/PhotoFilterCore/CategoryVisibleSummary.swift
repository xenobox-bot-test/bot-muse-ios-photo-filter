import Foundation
extension FavoritePresetModel {
    public var visibleCategorySummaryText: String {
        "\(categorySummaryText), 보이는 필터 \(visiblePresets.count)개"
    }
}
