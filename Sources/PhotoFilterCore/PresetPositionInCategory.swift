import Foundation
extension FilterPreset {
    public var positionInCategoryText: String {
        let list = category.presets
        let index = (list.firstIndex(of: self) ?? 0) + 1
        return "\(category.displayName) \(index)/\(list.count)"
    }
}
