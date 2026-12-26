import Foundation
extension FilterCategory {
    public func randomPreset(excluding excluded: FilterPreset? = nil) -> FilterPreset? {
        let candidates = presets.filter { $0 != excluded }
        return candidates.randomElement() ?? presets.first
    }
}
