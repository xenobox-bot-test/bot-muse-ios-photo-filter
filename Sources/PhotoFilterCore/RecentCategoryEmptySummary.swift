import Foundation
extension RecentPresetModel {
    public var recentCategorySummaryOrEmptyText: String {
        recent.isEmpty ? "최근 사용 없음" : recentCategorySummaryText
    }
}
