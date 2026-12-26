import Foundation
extension PhotoEditorModel {
    public func applyNextPresetInCategory() {
        guard let preset = lastAppliedPreset?.nextInCategory else { return }
        applyPreset(preset, intensity: lastAppliedIntensity)
    }
    public func applyPreviousPresetInCategory() {
        guard let preset = lastAppliedPreset?.previousInCategory else { return }
        applyPreset(preset, intensity: lastAppliedIntensity)
    }
}
