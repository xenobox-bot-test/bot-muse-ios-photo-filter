import Foundation
import SwiftUI

public enum ExportOutcome: String, Codable, CaseIterable, Identifiable, Sendable {
    case succeeded
    case failed

    public var id: String { rawValue }
    public var displayName: String { self == .succeeded ? "성공" : "실패" }

    public init(from decoder: Decoder) throws {
        let rawValue = try decoder.singleValueContainer().decode(String.self)
        self = ExportOutcome(rawValue: rawValue) ?? .failed
    }
}

public struct ExportHistoryEntry: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var photoTitle: String {
        didSet { photoTitle = Self.normalized(photoTitle, limit: 120) }
    }
    public var presetName: String {
        didSet { presetName = Self.normalized(presetName, limit: 80) }
    }
    public var formatName: String {
        didSet { formatName = Self.normalized(formatName, limit: 20).uppercased() }
    }
    public var outcome: ExportOutcome
    public var failureReason: String? {
        didSet { failureReason = Self.optionalNormalized(failureReason, limit: 200) }
    }
    public var exportedAt: Date

    public init(
        id: UUID = UUID(),
        photoTitle: String,
        presetName: String,
        formatName: String,
        outcome: ExportOutcome,
        failureReason: String? = nil,
        exportedAt: Date = Date()
    ) {
        self.id = id
        self.photoTitle = Self.normalized(photoTitle, limit: 120)
        self.presetName = Self.normalized(presetName, limit: 80)
        self.formatName = Self.normalized(formatName, limit: 20).uppercased()
        self.outcome = outcome
        self.failureReason = outcome == .failed ? Self.optionalNormalized(failureReason, limit: 200) : nil
        self.exportedAt = exportedAt
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case photoTitle
        case presetName
        case formatName
        case outcome
        case failureReason
        case exportedAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID(),
            photoTitle: try container.decode(String.self, forKey: .photoTitle),
            presetName: try container.decodeIfPresent(String.self, forKey: .presetName) ?? "",
            formatName: try container.decodeIfPresent(String.self, forKey: .formatName) ?? "",
            outcome: try container.decodeIfPresent(ExportOutcome.self, forKey: .outcome) ?? .failed,
            failureReason: try container.decodeIfPresent(String.self, forKey: .failureReason),
            exportedAt: try container.decodeIfPresent(Date.self, forKey: .exportedAt) ?? Date(timeIntervalSince1970: 0)
        )
    }

    public var isValid: Bool {
        !photoTitle.isEmpty && !formatName.isEmpty
    }

    public var summaryText: String {
        let preset = presetName.isEmpty ? "프리셋 없음" : presetName
        return "\(photoTitle) · \(preset) · \(formatName) · \(outcome.displayName)"
    }

    public var accessibilitySummaryText: String {
        AccessibilityText.bounded(outcome == .failed ? "\(summaryText), \(failureReason ?? "실패 이유 없음")" : summaryText)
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

public struct ExportHistoryStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [ExportHistoryEntry] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([ExportHistoryEntry].self, from: data))
    }

    public func save(_ entries: [ExportHistoryEntry]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(entries)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ entries: [ExportHistoryEntry]) -> [ExportHistoryEntry] {
        var seen: Set<UUID> = []
        return Array(entries.filter { $0.isValid && seen.insert($0.id).inserted }.prefix(200))
    }
}

@MainActor
public final class ExportHistoryModel: ObservableObject {
    @Published public private(set) var entries: [ExportHistoryEntry]
    @Published public private(set) var errorMessage: String?
    private let store: ExportHistoryStore
    public let maxEntryCount: Int

    public var entryCount: Int { entries.count }
    public var successCount: Int { entries.filter { $0.outcome == .succeeded }.count }
    public var failureCount: Int { entries.filter { $0.outcome == .failed }.count }
    public var failedEntries: [ExportHistoryEntry] { entries.filter { $0.outcome == .failed } }
    public var summaryText: String { "내보내기 \(entryCount)건, 성공 \(successCount)건, 실패 \(failureCount)건" }
    public var successRateText: String {
        guard entryCount > 0 else { return "내보내기 기록 없음" }
        return "성공률 \(Int((Double(successCount) / Double(entryCount) * 100).rounded()))%"
    }

    public init(store: ExportHistoryStore, maxEntryCount: Int = 200) {
        self.store = store
        self.maxEntryCount = min(200, max(1, maxEntryCount))
        do {
            entries = Array(try store.load().prefix(self.maxEntryCount))
            errorMessage = nil
        } catch {
            entries = []
            errorMessage = "내보내기 기록을 읽을 수 없어요"
        }
    }

    @discardableResult
    public func record(photoTitle: String, presetName: String, formatName: String, outcome: ExportOutcome, failureReason: String? = nil, now: Date = Date()) -> Bool {
        let entry = ExportHistoryEntry(photoTitle: photoTitle, presetName: presetName, formatName: formatName, outcome: outcome, failureReason: failureReason, exportedAt: now)
        guard entry.isValid else {
            errorMessage = "사진 제목과 내보내기 형식을 입력해 주세요"
            return false
        }
        entries.insert(entry, at: 0)
        entries = Array(entries.prefix(maxEntryCount))
        return persist()
    }

    @discardableResult
    public func markRetried(_ entryID: UUID, now: Date = Date()) -> Bool {
        guard let index = entries.firstIndex(where: { $0.id == entryID }) else {
            errorMessage = "다시 시도할 기록을 찾을 수 없어요"
            return false
        }
        guard entries[index].outcome == .failed else { return false }
        entries[index].outcome = .succeeded
        entries[index].failureReason = nil
        entries[index].exportedAt = now
        return persist()
    }

    @discardableResult
    public func delete(_ entryID: UUID) -> Bool {
        let count = entries.count
        entries.removeAll { $0.id == entryID }
        guard entries.count < count else { return false }
        return persist()
    }

    @discardableResult
    public func clearFailed() -> Int {
        let count = entries.count
        entries.removeAll { $0.outcome == .failed }
        let removed = count - entries.count
        guard removed > 0 else { return 0 }
        return persist() ? removed : 0
    }

    public func search(_ query: String) -> [ExportHistoryEntry] {
        let clean = String(query.trimmingCharacters(in: .whitespacesAndNewlines).prefix(120))
        guard !clean.isEmpty else { return entries }
        return entries.filter {
            $0.photoTitle.localizedCaseInsensitiveContains(clean)
                || $0.presetName.localizedCaseInsensitiveContains(clean)
                || $0.formatName.localizedCaseInsensitiveContains(clean)
        }
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            entries = Array(try store.load().prefix(maxEntryCount))
            errorMessage = nil
            return true
        } catch {
            errorMessage = "내보내기 기록을 읽을 수 없어요"
            return false
        }
    }

    @discardableResult
    public func clearError() -> Bool {
        guard errorMessage != nil else { return false }
        errorMessage = nil
        return true
    }

    private func persist() -> Bool {
        do {
            try store.save(entries)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "내보내기 기록을 저장할 수 없어요"
            return false
        }
    }
}

public struct ExportHistoryView: View {
    @ObservedObject private var model: ExportHistoryModel
    @State private var query = ""
    @State private var showsFailedOnly = false

    public init(model: ExportHistoryModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("내보내기 기록")
                .font(.headline)
            Text(model.summaryText)
            Text(model.successRateText)
                .font(.caption)
                .foregroundStyle(.secondary)
            TextField("제목, 프리셋, 형식으로 검색", text: $query)
                .accessibilityLabel("내보내기 기록 검색")
            Toggle("실패한 기록만 보기", isOn: $showsFailedOnly)
            let visible = model.search(query).filter { !showsFailedOnly || $0.outcome == .failed }
            if visible.isEmpty {
                Text(model.entryCount == 0 ? "아직 내보내기 기록이 없어요" : "조건에 맞는 기록이 없어요")
                    .foregroundStyle(.secondary)
            } else {
                List(visible) { entry in
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(entry.summaryText)
                            Spacer()
                            if entry.outcome == .failed {
                                Button("다시 시도 완료") {
                                    model.markRetried(entry.id)
                                }
                                .font(.caption)
                                .accessibilityLabel("\(entry.photoTitle) 다시 시도 완료로 표시")
                            }
                            Button("지우기") {
                                model.delete(entry.id)
                            }
                            .font(.caption)
                            .accessibilityLabel("\(entry.photoTitle) 내보내기 기록 지우기")
                        }
                        if let failureReason = entry.failureReason {
                            Text(failureReason)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(entry.accessibilitySummaryText)
                }
            }
            if model.failureCount > 0 {
                Button("실패 기록 모두 지우기") {
                    model.clearFailed()
                }
            }
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
        }
    }
}
