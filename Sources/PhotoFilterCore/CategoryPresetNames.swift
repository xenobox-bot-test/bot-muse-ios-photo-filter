import Foundation
extension FilterCategory {
    public var presetNamesText: String { presets.map(\.displayName).joined(separator: ", ") }
}
