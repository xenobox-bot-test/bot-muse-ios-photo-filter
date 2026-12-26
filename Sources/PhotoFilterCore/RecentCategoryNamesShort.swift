import Foundation
@MainActor public extension RecentPresetModel {
    func recentNamesShort(in category: FilterCategory) -> String {
        let names = recentNames(in: category).split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        if names.count <= 3 { return names.joined(separator: ", ") }
        return names.prefix(3).joined(separator: ", ") + " 외 \(names.count - 3)개"
    }
}
