import Foundation
import SwiftUI

public enum PhotoReviewDecision: String, Codable, CaseIterable, Sendable {
    case pending
    case keep
    case archive
    case deleteCandidate

    public var title: String {
        switch self {
        case .pending: return "검토 전"
        case .keep: return "남기기"
        case .archive: return "보관하기"
        case .deleteCandidate: return "삭제 후보"
        }
    }
}

public struct PhotoReviewItem: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var photoID: UUID
    public var decision: PhotoReviewDecision
    public var dueAt: Date
    public var note: String
    public var updatedAt: Date

    public init(id: UUID = UUID(), photoID: UUID, decision: PhotoReviewDecision = .pending, dueAt: Date, note: String = "", updatedAt: Date = Date()) {
        self.id = id
        self.photoID = photoID
        self.decision = decision
        self.dueAt = dueAt
        self.note = String(note.trimmingCharacters(in: .whitespacesAndNewlines).prefix(240))
        self.updatedAt = updatedAt
    }

    public func isOverdue(at date: Date = Date()) -> Bool {
        decision == .pending && dueAt < date
    }

    public var summaryText: String {
        note.isEmpty ? decision.title : "\(decision.title) · \(note)"
    }
}

public struct PhotoReviewStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }

    public func load() throws -> [PhotoReviewItem] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([PhotoReviewItem].self, from: data))
    }

    public func save(_ items: [PhotoReviewItem]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(items)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ items: [PhotoReviewItem]) -> [PhotoReviewItem] {
        var seenIDs: Set<UUID> = []
        var seenPhotoIDs: Set<UUID> = []
        let clean = items.map { PhotoReviewItem(id: $0.id, photoID: $0.photoID, decision: $0.decision, dueAt: $0.dueAt, note: $0.note, updatedAt: $0.updatedAt) }
        return Array(clean.filter { seenIDs.insert($0.id).inserted && seenPhotoIDs.insert($0.photoID).inserted }.prefix(1000))
    }
}

@MainActor
public final class PhotoReviewModel: ObservableObject {
    @Published public private(set) var items: [PhotoReviewItem]
    @Published public private(set) var errorMessage: String?
    private let store: PhotoReviewStore

    public init(store: PhotoReviewStore) {
        self.store = store
        do {
            items = try store.load()
            errorMessage = nil
        } catch {
            items = []
            errorMessage = "사진 검토 목록을 읽을 수 없어요"
        }
    }

    public var pendingCount: Int { items.filter { $0.decision == .pending }.count }
    public func overdueCount(at date: Date = Date()) -> Int { items.filter { $0.isOverdue(at: date) }.count }
    public var summaryText: String { "검토할 사진 \(pendingCount)개 · 전체 \(items.count)개" }

    public func sortedItems(at date: Date = Date()) -> [PhotoReviewItem] {
        items.sorted {
            if $0.isOverdue(at: date) != $1.isOverdue(at: date) { return $0.isOverdue(at: date) }
            if $0.dueAt != $1.dueAt { return $0.dueAt < $1.dueAt }
            return $0.id.uuidString < $1.id.uuidString
        }
    }

    @discardableResult
    public func enqueue(photoID: UUID, dueAt: Date, note: String = "") -> Bool {
        guard !items.contains(where: { $0.photoID == photoID }) else {
            errorMessage = "이미 검토 목록에 있는 사진이에요"
            return false
        }
        guard items.count < 1000 else {
            errorMessage = "검토 목록은 최대 1000개까지 만들 수 있어요"
            return false
        }
        return persist(items + [PhotoReviewItem(photoID: photoID, dueAt: dueAt, note: note)])
    }

    @discardableResult
    public func decide(_ id: UUID, decision: PhotoReviewDecision, at date: Date = Date()) -> Bool {
        guard let index = items.firstIndex(where: { $0.id == id }) else {
            errorMessage = "검토할 사진을 찾을 수 없어요"
            return false
        }
        var next = items
        next[index].decision = decision
        next[index].updatedAt = date
        return persist(next)
    }

    @discardableResult
    public func removeCompleted() -> Bool {
        let next = items.filter { $0.decision == .pending }
        guard next.count < items.count else {
            errorMessage = "정리할 완료 항목이 없어요"
            return false
        }
        return persist(next)
    }

    private func persist(_ next: [PhotoReviewItem]) -> Bool {
        do {
            try store.save(next)
            items = PhotoReviewStore.normalized(next)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "사진 검토 목록을 저장할 수 없어요"
            return false
        }
    }
}

public struct PhotoReviewQueueView: View {
    @ObservedObject private var model: PhotoReviewModel
    public let library: PhotoLibrary
    @State private var selectedPhotoID: UUID?

    public init(model: PhotoReviewModel, library: PhotoLibrary) {
        self.model = model
        self.library = library
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("사진 검토").font(.headline)
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            Picker("사진", selection: $selectedPhotoID) {
                Text("사진을 골라 주세요").tag(UUID?.none)
                ForEach(library.photos) { photo in
                    Text("\(photo.title) · \(photo.album)").tag(UUID?.some(photo.id))
                }
            }
            Button("내일까지 검토하기") {
                guard let selectedPhotoID else { return }
                model.enqueue(photoID: selectedPhotoID, dueAt: Date().addingTimeInterval(86400))
            }
            .disabled(selectedPhotoID == nil)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.items.isEmpty {
                Text("검토할 사진이 없어요").foregroundStyle(.secondary)
            } else {
                List(model.sortedItems()) { item in
                    let photo = library.photos.first { $0.id == item.photoID }
                    VStack(alignment: .leading, spacing: 6) {
                        Text(photo?.title ?? "사진을 찾을 수 없어요")
                        Text(item.isOverdue() ? "기한이 지났어요 · \(item.summaryText)" : item.summaryText)
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            ForEach(PhotoReviewDecision.allCases, id: \.self) { decision in
                                Button(decision.title) { model.decide(item.id, decision: decision) }
                            }
                        }
                        .font(.caption)
                    }
                    .accessibilityLabel(AccessibilityText.bounded("\(photo?.title ?? "사진 없음"), \(item.summaryText)"))
                }
                Button("완료한 항목 정리하기") { model.removeCompleted() }
            }
        }
    }
}
