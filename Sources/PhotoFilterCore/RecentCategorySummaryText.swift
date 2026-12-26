import Foundation
extension RecentPresetModel {
    public var recentCategorySummaryText: String {
        FilterCategory.allCases.map { "\($0.displayName) \(recentCount(in: $0))개" }.joined(separator: ", ")
    }
}
