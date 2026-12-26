import Foundation
extension FilterCategory {
    public var recommendedIntensity: Double {
        switch self {
        case .basic: return 1
        case .mood: return 0.8
        case .nature: return 0.9
        case .place: return 0.85
        case .tree: return 0.75
        }
    }
}
extension FilterPreset {
    public var recommendedIntensity: Double { category.recommendedIntensity }
}
