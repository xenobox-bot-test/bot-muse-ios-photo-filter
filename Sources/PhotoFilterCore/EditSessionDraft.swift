import Foundation
import SwiftUI

public struct EditSessionDraft: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var photoTitle: String
    public var album: String
    public var state: EditState
    public var note: String?
    public var createdAt: Date
    public var updatedAt: Date

    private enum CodingKeys: String, CodingKey {
        case id
        case photoTitle
        case album
        case state
        case note
        case createdAt
        case updatedAt
    }

    public init(
        id: UUID = UUID(),
        photoTitle: String,
        album: String,
        state: EditState = EditState(),
        note: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.photoTitle = Self.normalized(photoTitle, limit: 120)
        self.album = Self.normalized(album, limit: 80)
        self.state = state
        self.note = Self.optionalNormalized(note, limit: 200)
        self.createdAt = createdAt
        self.updatedAt = max(createdAt, updatedAt)
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date(timeIntervalSince1970: 0)
        self.init(
            id: try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID(),
            photoTitle: try container.decode(String.self, forKey: .photoTitle),
            album: try container.decode(String.self, forKey: .album),
            state: try container.decodeIfPresent(EditState.self, forKey: .state) ?? EditState(),
            note: try container.decodeIfPresent(String.self, forKey: .note),
            createdAt: createdAt,
            updatedAt: try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? createdAt
        )
    }

    public var isValid: Bool {
        !photoTitle.isEmpty && !album.isEmpty
    }

    public var hasChanges: Bool {
        !state.settings.isIdentity
            || state.cropRect != nil
            || state.quarterTurns != 0
            || state.presetRawValue?.isEmpty == false
    }

    public var summaryText: String {
        let preset = state.presetRawValue.flatMap { $0.isEmpty ? nil : $0 } ?? "프리셋 없음"
        return "\(photoTitle) · \(album) · \(preset) · 회전 \(state.quarterTurns * 90)도"
    }

    public var accessibilitySummaryText: String {
        AccessibilityText.bounded(note.map { "편집 초안, \(summaryText), 메모 \($0)" } ?? "편집 초안, \(summaryText)")
    }

    func matches(photoTitle: String, album: String) -> Bool {
        self.photoTitle.localizedCaseInsensitiveCompare(Self.normalized(photoTitle, limit: 120)) == .orderedSame
            && self.album.localizedCaseInsensitiveCompare(Self.normalized(album, limit: 80)) == .orderedSame
    }

    static func normalized(_ value: String, limit: Int) -> String {
        String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
    }

    static func optionalNormalized(_ value: String?, limit: Int) -> String? {
        guard let value else { return nil }
        let clean = normalized(value, limit: limit)
        return clean.isEmpty ? nil : clean
    }
}

public struct EditSessionDraftStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [EditSessionDraft] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([EditSessionDraft].self, from: data))
    }

    public func save(_ drafts: [EditSessionDraft]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(drafts)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ drafts: [EditSessionDraft]) -> [EditSessionDraft] {
        var seenIDs: Set<UUID> = []
        var seenPhotos: Set<String> = []
        let sorted = drafts.sorted { $0.updatedAt > $1.updatedAt }
        return Array(
            sorted.filter { draft in
                let key = "\(draft.photoTitle.lowercased())|\(draft.album.lowercased())"
                return draft.isValid && seenIDs.insert(draft.id).inserted && seenPhotos.insert(key).inserted
            }.prefix(100)
        )
    }
}

@MainActor
public final class EditSessionDraftModel: ObservableObject {
    @Published public private(set) var drafts: [EditSessionDraft]
    @Published public private(set) var errorMessage: String?
    private let store: EditSessionDraftStore
    public let maxDraftCount: Int

    public init(store: EditSessionDraftStore, maxDraftCount: Int = 100) {
        self.store = store
        self.maxDraftCount = min(100, max(1, maxDraftCount))
        do {
            drafts = Array(try store.load().prefix(self.maxDraftCount))
            errorMessage = nil
        } catch {
            drafts = []
            errorMessage = "편집 초안을 읽을 수 없어요"
        }
    }

    public var changedCount: Int { drafts.filter(\.hasChanges).count }
    public var summaryText: String { "편집 초안 \(drafts.count)개 · 변경 있음 \(changedCount)개" }
    public var mostRecentDraft: EditSessionDraft? { drafts.first }

    public func draft(photoTitle: String, album: String) -> EditSessionDraft? {
        drafts.first { $0.matches(photoTitle: photoTitle, album: album) }
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            drafts = Array(try store.load().prefix(maxDraftCount))
            errorMessage = nil
            return true
        } catch {
            errorMessage = "편집 초안을 읽을 수 없어요"
            return false
        }
    }

    @discardableResult
    public func saveDraft(photoTitle: String, album: String, state: EditState, note: String? = nil, updatedAt: Date = Date()) -> Bool {
        let cleanTitle = EditSessionDraft.normalized(photoTitle, limit: 120)
        let cleanAlbum = EditSessionDraft.normalized(album, limit: 80)
        guard !cleanTitle.isEmpty, !cleanAlbum.isEmpty else {
            errorMessage = "사진 제목과 앨범을 입력해 주세요"
            return false
        }
        var next = drafts
        if let index = next.firstIndex(where: { $0.matches(photoTitle: cleanTitle, album: cleanAlbum) }) {
            let existing = next.remove(at: index)
            next.insert(
                EditSessionDraft(
                    id: existing.id,
                    photoTitle: cleanTitle,
                    album: cleanAlbum,
                    state: state,
                    note: note,
                    createdAt: existing.createdAt,
                    updatedAt: updatedAt
                ),
                at: 0
            )
        } else {
            guard next.count < maxDraftCount else {
                errorMessage = "편집 초안은 최대 \(maxDraftCount)개까지 저장할 수 있어요"
                return false
            }
            next.insert(
                EditSessionDraft(photoTitle: cleanTitle, album: cleanAlbum, state: state, note: note, createdAt: updatedAt, updatedAt: updatedAt),
                at: 0
            )
        }
        return persist(next)
    }

    @discardableResult
    public func discard(_ id: UUID) -> Bool {
        let next = drafts.filter { $0.id != id }
        guard next.count < drafts.count else {
            errorMessage = "지울 편집 초안을 찾을 수 없어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func discard(photoTitle: String, album: String) -> Bool {
        guard let draft = draft(photoTitle: photoTitle, album: album) else {
            errorMessage = "지울 편집 초안을 찾을 수 없어요"
            return false
        }
        return discard(draft.id)
    }

    @discardableResult
    public func discardAll() -> Int {
        let count = drafts.count
        guard count > 0 else { return 0 }
        return persist([]) ? count : 0
    }

    @discardableResult
    public func prune(olderThanDays days: Int, now: Date = Date()) -> Int {
        let boundedDays = min(max(days, 1), 3650)
        let cutoff = now.addingTimeInterval(-Double(boundedDays) * 86_400)
        let next = drafts.filter { $0.updatedAt >= cutoff }
        let removed = drafts.count - next.count
        guard removed > 0 else { return 0 }
        return persist(next) ? removed : 0
    }

    @discardableResult
    public func clearError() -> Bool {
        guard errorMessage != nil else { return false }
        errorMessage = nil
        return true
    }

    private func persist(_ next: [EditSessionDraft]) -> Bool {
        do {
            try store.save(next)
            drafts = EditSessionDraftStore.normalized(next)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "편집 초안을 저장할 수 없어요"
            return false
        }
    }
}

public struct EditSessionDraftView: View {
    @ObservedObject private var model: EditSessionDraftModel
    @State private var photoTitle = ""
    @State private var album = ""
    @State private var note = ""
    @State private var presetName = ""
    @State private var exposure = 0.0
    @State private var contrast = 1.0
    @State private var saturation = 1.0
    @State private var intensity = 1.0
    @State private var quarterTurns = 0

    public init(model: EditSessionDraftModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("편집 초안").font(.headline)
            TextField("사진 제목", text: $photoTitle)
            TextField("앨범", text: $album)
            TextField("메모", text: $note)
            TextField("프리셋 이름", text: $presetName)
            sliderRow(title: "노출", value: $exposure, range: -2...2)
            sliderRow(title: "대비", value: $contrast, range: 0.5...1.5)
            sliderRow(title: "채도", value: $saturation, range: 0...2)
            sliderRow(title: "프리셋 강도", value: $intensity, range: 0...1)
            Stepper("회전 \(quarterTurns * 90)도", value: $quarterTurns, in: 0...3)
            Button("초안 저장") {
                let cleanPreset = presetName.trimmingCharacters(in: .whitespacesAndNewlines)
                model.saveDraft(
                    photoTitle: photoTitle,
                    album: album,
                    state: EditState(
                        settings: FilterSettings(exposure: exposure, contrast: contrast, saturation: saturation),
                        quarterTurns: quarterTurns,
                        presetRawValue: cleanPreset.isEmpty ? nil : cleanPreset,
                        presetIntensity: intensity
                    ),
                    note: note
                )
            }
            Text(model.summaryText)
                .font(.caption)
                .foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            if model.drafts.isEmpty {
                Text("저장된 편집 초안이 없어요")
                    .foregroundStyle(.secondary)
            } else {
                List(model.drafts) { draft in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(draft.photoTitle)
                        Text(draft.summaryText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let note = draft.note {
                            Text(note).font(.caption)
                        }
                        HStack {
                            Button("이어서 편집") { restore(draft) }
                            Button("삭제", role: .destructive) { model.discard(draft.id) }
                        }
                        .font(.caption)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(draft.accessibilitySummaryText)
                }
                HStack {
                    Button("30일 지난 초안 정리") { model.prune(olderThanDays: 30) }
                    Button("모두 지우기", role: .destructive) { model.discardAll() }
                }
            }
        }
    }

    private func sliderRow(title: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(title) \(String(format: "%.2f", value.wrappedValue))")
                .font(.caption)
                .foregroundStyle(.secondary)
            Slider(value: value, in: range)
        }
    }

    private func restore(_ draft: EditSessionDraft) {
        photoTitle = draft.photoTitle
        album = draft.album
        note = draft.note ?? ""
        presetName = draft.state.presetRawValue ?? ""
        exposure = draft.state.settings.exposure
        contrast = draft.state.settings.contrast
        saturation = draft.state.settings.saturation
        intensity = draft.state.presetIntensity
        quarterTurns = draft.state.quarterTurns
    }
}
