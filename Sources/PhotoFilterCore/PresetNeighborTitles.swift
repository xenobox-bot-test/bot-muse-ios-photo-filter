import Foundation
public extension PhotoEditorModel {
    var previousPresetTitle: String { lastAppliedPreset?.previousInCategory.map { "이전 \($0.displayName)" } ?? "이전 필터" }
    var nextPresetTitle: String { lastAppliedPreset?.nextInCategory.map { "다음 \($0.displayName)" } ?? "다음 필터" }
}
