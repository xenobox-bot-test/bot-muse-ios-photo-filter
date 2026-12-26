import Foundation
extension RecentPresetModel {
    public func recentCount(in category: FilterCategory) -> Int {
        recent.filter { $0.category == category }.count
    }
}
