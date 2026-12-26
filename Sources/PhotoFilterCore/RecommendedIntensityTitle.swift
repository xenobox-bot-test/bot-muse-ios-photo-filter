import Foundation
public extension FilterPreset {
    var recommendedIntensityTitle: String { "추천 강도 \(Int((recommendedIntensity * 100).rounded()))% 적용" }
}
