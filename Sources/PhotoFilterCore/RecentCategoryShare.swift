import Foundation
extension RecentPresetModel {
    public func recentSharePercent(in category: FilterCategory) -> Int {
        guard !recent.isEmpty else { return 0 }
        return Int((Double(recentCount(in: category)) / Double(recent.count) * 100).rounded())
    }
}
