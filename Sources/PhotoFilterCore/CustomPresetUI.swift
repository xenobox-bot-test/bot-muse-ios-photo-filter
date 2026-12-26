import Foundation
import SwiftUI

@MainActor
public final class CustomPresetModel: ObservableObject {
    @Published public private(set) var presets: [CustomPreset] = []
    @Published public private(set) var errorMessage: String?
    private let store: PresetStore
    public let maxPresetCount: Int
    public var presetCount: Int { presets.count }
    public var remainingPresetCount: Int { max(0, maxPresetCount - presets.count) }
    public var hasError: Bool { errorMessage != nil }
    public func applyButtonTitle(for preset: CustomPreset, editor: PhotoEditorModel) -> String {
        editor.settings == preset.settings ? "✓ \(preset.name)" : preset.name
    }
    public func deleteButtonTitle(for preset: CustomPreset) -> String { "삭제 \(preset.name)" }
    public var presetFullSummaryText: String { "\(presetSummaryText) \(presetLimitText)" }
    public var presetSummaryText: String { "\(presetCountText) \(remainingPresetText)" }
    public var presetErrorText: String { errorMessage ?? "프리셋 오류 없음" }
    public var presetLimitText: String { "최대 프리셋 \(maxPresetCount)개" }
    public var remainingPresetText: String { "남은 프리셋 \(remainingPresetCount)개" }
    public var presetCountText: String { "프리셋 \(presetCount)개" }
    public func saveButtonTitle(name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "저장" : "저장 \(trimmed)"
    }

    public init(store: PresetStore, maxPresetCount: Int = 100) {
        self.store = store
        self.maxPresetCount = min(100, max(1, maxPresetCount))
        reload()
    }

    public static func applicationSupport() -> CustomPresetModel {
        let directory = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        return CustomPresetModel(store: PresetStore(fileURL: directory.appendingPathComponent("custom-presets.json")))
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            presets = try store.load()
            errorMessage = nil
            return true
        } catch {
            errorMessage = "프리셋을 읽을 수 없어요"
            return false
        }
    }

    @discardableResult
    public func clearError() -> Bool {
        guard errorMessage != nil else { return false }
        errorMessage = nil
        return true
    }

    @discardableResult
    public func save(name: String, settings: FilterSettings) -> Bool {
        let trimmed = String(String(name.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        guard !trimmed.isEmpty else {
            errorMessage = "프리셋 이름을 입력해 주세요"
            return false
        }
        let replacing = presets.contains { $0.name.localizedCaseInsensitiveCompare(trimmed) == .orderedSame }
        guard replacing || presets.count < maxPresetCount else {
            errorMessage = "프리셋은 최대 \(maxPresetCount)개까지 저장할 수 있어요"
            return false
        }
        presets.removeAll { $0.name.localizedCaseInsensitiveCompare(trimmed) == .orderedSame }
        presets.append(CustomPreset(name: trimmed, settings: settings))
        return persist()
    }

    public func contains(name: String) -> Bool {
        let clean = String(String(name.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        return presets.contains { $0.name.localizedCaseInsensitiveCompare(clean) == .orderedSame }
    }

    public func search(_ query: String) -> [CustomPreset] {
        let normalized = String(query.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        guard !normalized.isEmpty else { return presets }
        return presets.filter { $0.name.localizedCaseInsensitiveContains(normalized) }
    }

    @discardableResult
    public func delete(_ preset: CustomPreset) -> Bool {
        let count = presets.count
        presets.removeAll { $0.id == preset.id }
        guard presets.count < count else { return false }
        return persist()
    }

    @discardableResult
    public func delete(name: String) -> Bool {
        let clean = String(String(name.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        guard let preset = presets.first(where: { $0.name.localizedCaseInsensitiveCompare(clean) == .orderedSame }) else { return false }
        return delete(preset)
    }

    @discardableResult
    public func deleteAll() -> Int {
        let count = presets.count
        guard count > 0 else { return 0 }
        presets = []
        return persist() ? count : 0
    }

    @discardableResult
    public func rename(_ preset: CustomPreset, to newName: String) -> Bool {
        let clean = String(String(newName.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        guard !clean.isEmpty else {
            errorMessage = "프리셋 이름을 입력해 주세요"
            return false
        }
        guard let index = presets.firstIndex(where: { $0.id == preset.id }) else { return false }
        guard presets[index].name != clean else { return false }
        guard !presets.contains(where: { $0.id != preset.id && $0.name.localizedCaseInsensitiveCompare(clean) == .orderedSame }) else {
            errorMessage = "같은 이름의 프리셋이 이미 있어요"
            return false
        }
        presets[index].name = clean
        errorMessage = nil
        return persist()
    }

    @discardableResult
    public func rename(name: String, to newName: String) -> Bool {
        let clean = String(String(name.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        guard let preset = presets.first(where: { $0.name.localizedCaseInsensitiveCompare(clean) == .orderedSame }) else { return false }
        return rename(preset, to: newName)
    }

    @discardableResult
    public func apply(_ preset: CustomPreset, to editor: PhotoEditorModel) -> Bool {
        guard presets.contains(where: { $0.id == preset.id }) else { return false }
        editor.applySettings(preset.settings)
        editor.clearLastAppliedPreset()
        return true
    }

    @discardableResult
    public func apply(name: String, to editor: PhotoEditorModel) -> Bool {
        let clean = String(String(name.prefix(500)).trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        guard let preset = presets.first(where: { $0.name.localizedCaseInsensitiveCompare(clean) == .orderedSame }) else { return false }
        return apply(preset, to: editor)
    }

    private func persist() -> Bool {
        do {
            try store.save(presets)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "프리셋을 저장할 수 없어요"
            return false
        }
    }
}

public struct CustomPresetView: View {
    @ObservedObject private var model: CustomPresetModel
    @ObservedObject private var editor: PhotoEditorModel
    @State private var name = ""

    public init(model: CustomPresetModel, editor: PhotoEditorModel) {
        self.model = model
        self.editor = editor
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                TextField("프리셋 이름", text: $name)
                Button(editor.suggestedCustomPresetButtonTitle) { name = editor.suggestedCustomPresetName }
                    .accessibilityHint("지금 필터 이름으로 프리셋 이름을 채웁니다")
                Button(model.saveButtonTitle(name: name)) {
                    if model.save(name: name, settings: editor.settings) {
                        name = ""
                    }
                }
            }
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            Text(model.presetCountText)
            Text(model.remainingPresetText)
            Text(model.presetLimitText)
            Text(model.presetErrorText)
            Text(model.presetSummaryText)
            Text(model.presetFullSummaryText)
            ForEach(model.presets) { preset in
                HStack {
                    Button(model.applyButtonTitle(for: preset, editor: editor)) {
                        model.apply(preset, to: editor)
                    }
                    .accessibilityLabel("\(preset.accessibilitySummaryText) 적용")
                    Spacer()
                    Button(model.deleteButtonTitle(for: preset), role: .destructive) {
                        model.delete(preset)
                    }
                    .accessibilityLabel("프리셋 \(preset.name) 삭제")
                }
            }
        }
    }
}
