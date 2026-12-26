import Foundation
extension FilterPreset {
    public var nextInCategory: FilterPreset? {
        let list = category.presets
        guard let index = list.firstIndex(of: self) else { return nil }
        return list[(index + 1) % list.count]
    }
    public var previousInCategory: FilterPreset? {
        let list = category.presets
        guard let index = list.firstIndex(of: self) else { return nil }
        return list[(index + list.count - 1) % list.count]
    }
}
