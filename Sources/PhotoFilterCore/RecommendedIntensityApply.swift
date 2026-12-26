import Foundation
extension PhotoEditorModel {
    public func applyRecommendedIntensity() {
        guard let preset = lastAppliedPreset else { return }
        applyPreset(preset, intensity: preset.recommendedIntensity)
    }
}
