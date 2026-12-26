import Foundation
extension RecentPresetModel {
    public var mostUsedRecentCategory: FilterCategory? {
        FilterCategory.allCases.max { recentCount(in: $0) < recentCount(in: $1) }
    }
}
