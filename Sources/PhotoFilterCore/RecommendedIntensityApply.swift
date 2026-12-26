import Foundation
extension PhotoEditorModel {
    public func applyRecommendedIntensity() {
        guard let preset = lastAppliedPreset else { return }
        apply(preset, intensity: preset.recommendedIntensity)
    }
}
