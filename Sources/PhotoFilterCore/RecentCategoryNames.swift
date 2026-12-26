import Foundation
extension RecentPresetModel {
    public func recentNames(in category: FilterCategory) -> String {
        recent.filter { $0.category == category }.map(\.displayName).joined(separator: ", ")
    }
}
