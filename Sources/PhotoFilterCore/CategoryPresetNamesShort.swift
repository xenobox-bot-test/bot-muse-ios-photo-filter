import Foundation
public extension FilterCategory {
    var presetNamesShortText: String {
        let names = presets.map(\.displayName)
        if names.count <= 3 { return names.joined(separator: ", ") }
        return names.prefix(3).joined(separator: ", ") + " 외 \(names.count - 3)개"
    }
}
