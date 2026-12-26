import Foundation
import SwiftUI

public enum BatchExportFormat: String, Codable, CaseIterable, Identifiable, Sendable {
    case png
    case jpeg

    public var id: String { rawValue }
    public var displayName: String { self == .png ? "PNG" : "JPEG" }
    public var fileExtension: String { self == .png ? "png" : "jpg" }
}

public enum BatchExportState: String, Codable, CaseIterable, Sendable {
    case pending
    case running
    case completed
    case failed

    public var displayName: String {
        switch self {
        case .pending: return "대기 중"
        case .running: return "내보내는 중"
        case .completed: return "완료"
        case .failed: return "실패"
        }
    }
}

public struct BatchExportJob: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var photoTitle: String
    public var album: String
    public var presetName: String
    public var format: BatchExportFormat
    public var quality: Double
    public var state: BatchExportState
    public var failureMessage: String?
    public var createdAt: Date

    private enum CodingKeys: String, CodingKey {
        case id
        case photoTitle
        case album
        case presetName
        case format
        case quality
        case state
        case failureMessage
        case createdAt
    }

    public init(
        id: UUID = UUID(),
        photoTitle: String,
        album: String,
        presetName: String = "원본",
        format: BatchExportFormat = .jpeg,
        quality: Double = 0.9,
        state: BatchExportState = .pending,
        failureMessage: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.photoTitle = Self.normalized(photoTitle, limit: 120)
        self.album = Self.normalized(album, limit: 80)
        let cleanPreset = Self.normalized(presetName, limit: 80)
        self.presetName = cleanPreset.isEmpty ? "원본" : cleanPreset
        self.format = format
        self.quality = format == .png ? 1 : Self.normalizedQuality(quality)
        self.state = state
        let cleanFailure = failureMessage.map { Self.normalized($0, limit: 200) }
        self.failureMessage = state == .failed && cleanFailure?.isEmpty == false ? cleanFailure : nil
        self.createdAt = createdAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID(),
            photoTitle: try container.decode(String.self, forKey: .photoTitle),
            album: try container.decode(String.self, forKey: .album),
            presetName: try container.decodeIfPresent(String.self, forKey: .presetName) ?? "원본",
            format: try container.decodeIfPresent(BatchExportFormat.self, forKey: .format) ?? .jpeg,
            quality: try container.decodeIfPresent(Double.self, forKey: .quality) ?? 0.9,
            state: try container.decodeIfPresent(BatchExportState.self, forKey: .state) ?? .pending,
            failureMessage: try container.decodeIfPresent(String.self, forKey: .failureMessage),
            createdAt: try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date(timeIntervalSince1970: 0)
        )
    }

    public var outputFileName: String {
        let base = photoTitle.isEmpty ? "photo-filter" : photoTitle
        return "\(base).\(format.fileExtension)"
    }

    public var summaryText: String {
        "\(photoTitle) · \(album) · \(presetName) · \(format.displayName) · \(state.displayName)"
    }

    public var accessibilitySummaryText: String {
        AccessibilityText.bounded(failureMessage.map { "\(summaryText), \($0)" } ?? summaryText)
    }

    static func normalized(_ value: String, limit: Int) -> String {
        String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
    }

    static func normalizedQuality(_ value: Double) -> Double {
        value.isFinite ? min(max(value, 0.1), 1) : 0.9
    }
}

public struct BatchExportStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [BatchExportJob] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([BatchExportJob].self, from: data))
    }

    public func save(_ jobs: [BatchExportJob]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(jobs)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ jobs: [BatchExportJob]) -> [BatchExportJob] {
        var seen: Set<UUID> = []
        return Array(jobs.filter { !$0.photoTitle.isEmpty && !$0.album.isEmpty && seen.insert($0.id).inserted }.prefix(200))
    }
}

@MainActor
public final class BatchExportQueueModel: ObservableObject {
    @Published public private(set) var jobs: [BatchExportJob]
    @Published public private(set) var errorMessage: String?
    private let store: BatchExportStore
    public let maxJobCount: Int

    public init(store: BatchExportStore, maxJobCount: Int = 200) {
        self.store = store
        self.maxJobCount = min(200, max(1, maxJobCount))
        do {
            jobs = Array(try store.load().prefix(self.maxJobCount))
            errorMessage = nil
        } catch {
            jobs = []
            errorMessage = "내보내기 목록을 읽을 수 없어요"
        }
    }

    public var pendingCount: Int { jobs.filter { $0.state == .pending }.count }
    public var runningCount: Int { jobs.filter { $0.state == .running }.count }
    public var completedCount: Int { jobs.filter { $0.state == .completed }.count }
    public var failedCount: Int { jobs.filter { $0.state == .failed }.count }
    public var progressFraction: Double {
        jobs.isEmpty ? 0 : Double(completedCount) / Double(jobs.count)
    }
    public var summaryText: String {
        "내보내기 \(jobs.count)개 · 대기 \(pendingCount)개 · 완료 \(completedCount)개 · 실패 \(failedCount)개"
    }
    public var nextPendingJob: BatchExportJob? { jobs.first { $0.state == .pending } }

    @discardableResult
    public func reload() -> Bool {
        do {
            jobs = Array(try store.load().prefix(maxJobCount))
            errorMessage = nil
            return true
        } catch {
            errorMessage = "내보내기 목록을 읽을 수 없어요"
            return false
        }
    }

    @discardableResult
    public func enqueue(photoTitle: String, album: String, presetName: String = "원본", format: BatchExportFormat = .jpeg, quality: Double = 0.9) -> Bool {
        let job = BatchExportJob(photoTitle: photoTitle, album: album, presetName: presetName, format: format, quality: quality)
        guard !job.photoTitle.isEmpty, !job.album.isEmpty else {
            errorMessage = "사진 제목과 앨범을 입력해 주세요"
            return false
        }
        guard jobs.count < maxJobCount else {
            errorMessage = "내보내기 작업은 최대 \(maxJobCount)개까지 쌓을 수 있어요"
            return false
        }
        guard !jobs.contains(where: {
            ($0.state == .pending || $0.state == .running)
                && $0.photoTitle.localizedCaseInsensitiveCompare(job.photoTitle) == .orderedSame
                && $0.album.localizedCaseInsensitiveCompare(job.album) == .orderedSame
                && $0.presetName.localizedCaseInsensitiveCompare(job.presetName) == .orderedSame
                && $0.format == job.format
        }) else {
            errorMessage = "같은 내보내기 작업이 이미 기다리고 있어요"
            return false
        }
        return persist(jobs + [job])
    }

    @discardableResult
    public func markRunning(_ id: UUID) -> Bool {
        update(id) { job in
            guard job.state == .pending || job.state == .failed else { return false }
            job.state = .running
            job.failureMessage = nil
            return true
        }
    }

    @discardableResult
    public func markCompleted(_ id: UUID) -> Bool {
        update(id) { job in
            guard job.state == .running || job.state == .pending else { return false }
            job.state = .completed
            job.failureMessage = nil
            return true
        }
    }

    @discardableResult
    public func markFailed(_ id: UUID, message: String) -> Bool {
        update(id) { job in
            guard job.state == .running || job.state == .pending else { return false }
            let clean = BatchExportJob.normalized(message, limit: 200)
            job.state = .failed
            job.failureMessage = clean.isEmpty ? "내보내기에 실패했어요" : clean
            return true
        }
    }

    @discardableResult
    public func retry(_ id: UUID) -> Bool {
        update(id) { job in
            guard job.state == .failed else { return false }
            job.state = .pending
            job.failureMessage = nil
            return true
        }
    }

    @discardableResult
    public func retryAllFailed() -> Int {
        let count = failedCount
        guard count > 0 else { return 0 }
        var next = jobs
        for index in next.indices where next[index].state == .failed {
            next[index].state = .pending
            next[index].failureMessage = nil
        }
        return persist(next) ? count : 0
    }

    @discardableResult
    public func remove(_ id: UUID) -> Bool {
        let next = jobs.filter { $0.id != id }
        guard next.count < jobs.count else {
            errorMessage = "지울 내보내기 작업을 찾을 수 없어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func clearCompleted() -> Int {
        let count = completedCount
        guard count > 0 else { return 0 }
        return persist(jobs.filter { $0.state != .completed }) ? count : 0
    }

    @discardableResult
    public func clearError() -> Bool {
        guard errorMessage != nil else { return false }
        errorMessage = nil
        return true
    }

    private func update(_ id: UUID, _ change: (inout BatchExportJob) -> Bool) -> Bool {
        guard let index = jobs.firstIndex(where: { $0.id == id }) else {
            errorMessage = "내보내기 작업을 찾을 수 없어요"
            return false
        }
        var next = jobs
        guard change(&next[index]) else {
            errorMessage = "지금 상태에서는 바꿀 수 없어요"
            return false
        }
        return persist(next)
    }

    private func persist(_ next: [BatchExportJob]) -> Bool {
        do {
            try store.save(next)
            jobs = BatchExportStore.normalized(next)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "내보내기 목록을 저장할 수 없어요"
            return false
        }
    }
}

public struct BatchExportQueueView: View {
    @ObservedObject private var model: BatchExportQueueModel
    @State private var photoTitle = ""
    @State private var album = ""
    @State private var presetName = "원본"
    @State private var format: BatchExportFormat = .jpeg
    @State private var quality = 0.9

    public init(model: BatchExportQueueModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("일괄 내보내기").font(.headline)
            TextField("사진 제목", text: $photoTitle)
            TextField("앨범", text: $album)
            TextField("프리셋", text: $presetName)
            Picker("형식", selection: $format) {
                ForEach(BatchExportFormat.allCases) { format in
                    Text(format.displayName).tag(format)
                }
            }
            if format == .jpeg {
                Slider(value: $quality, in: 0.1...1, step: 0.05) {
                    Text("품질")
                }
                Text("JPEG 품질 \(Int((quality * 100).rounded()))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Button("내보내기 목록에 추가") {
                if model.enqueue(photoTitle: photoTitle, album: album, presetName: presetName, format: format, quality: quality) {
                    photoTitle = ""
                }
            }
            ProgressView(value: model.progressFraction)
            Text(model.summaryText)
                .font(.caption)
                .foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            if model.jobs.isEmpty {
                Text("기다리는 내보내기 작업이 없어요")
                    .foregroundStyle(.secondary)
            } else {
                List(model.jobs) { job in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(job.outputFileName)
                        Text(job.summaryText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        if let failureMessage = job.failureMessage {
                            ErrorMessageView(message: failureMessage)
                        }
                        HStack {
                            if job.state == .pending {
                                Button("시작") { model.markRunning(job.id) }
                            }
                            if job.state == .running {
                                Button("완료") { model.markCompleted(job.id) }
                                Button("실패로 표시") { model.markFailed(job.id, message: "내보내기에 실패했어요") }
                            }
                            if job.state == .failed {
                                Button("다시 시도") { model.retry(job.id) }
                            }
                            Button("삭제", role: .destructive) { model.remove(job.id) }
                        }
                        .font(.caption)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(job.accessibilitySummaryText)
                }
                HStack {
                    Button("실패 모두 다시 시도") { model.retryAllFailed() }
                        .disabled(model.failedCount == 0)
                    Button("완료 지우기") { model.clearCompleted() }
                        .disabled(model.completedCount == 0)
                }
            }
        }
    }
}
