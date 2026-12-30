import Foundation
import SwiftUI

public enum AlbumDeliveryFormat: String, Codable, CaseIterable, Sendable {
    case original
    case edited
    case both
    public var title: String {
        switch self {
        case .original: return "원본"
        case .edited: return "편집본"
        case .both: return "원본과 편집본"
        }
    }
}

public enum AlbumDeliveryStatus: String, Codable, CaseIterable, Sendable {
    case draft
    case ready
    case sent
    public var title: String {
        switch self {
        case .draft: return "준비 중"
        case .ready: return "보낼 준비 완료"
        case .sent: return "보냄"
        }
    }
}

public struct AlbumDeliveryPlan: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var album: String
    public var recipientName: String
    public var format: AlbumDeliveryFormat
    public var minimumRating: Int
    public var dueAt: Date
    public var status: AlbumDeliveryStatus
    public var sentAt: Date?

    public init(id: UUID = UUID(), album: String, recipientName: String, format: AlbumDeliveryFormat, minimumRating: Int = 0, dueAt: Date, status: AlbumDeliveryStatus = .draft, sentAt: Date? = nil) {
        self.id = id
        self.album = String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.recipientName = String(recipientName.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.format = format
        self.minimumRating = min(5, max(0, minimumRating))
        self.dueAt = dueAt
        self.status = status
        self.sentAt = sentAt
    }

    public var isValid: Bool { !album.isEmpty && !recipientName.isEmpty }
    public func deliverablePhotos(in library: PhotoLibrary) -> [PhotoItem] {
        library.photos(album: album, tag: nil, includeArchived: false).filter { $0.rating >= minimumRating }
    }
    public func isOverdue(at date: Date = Date()) -> Bool { status != .sent && dueAt < date }
    public func summaryText(in library: PhotoLibrary) -> String {
        "\(album) → \(recipientName) · \(deliverablePhotos(in: library).count)장 · \(format.title) · \(status.title)"
    }
}

public struct AlbumDeliveryPlanStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }
    public func load() throws -> [AlbumDeliveryPlan] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([AlbumDeliveryPlan].self, from: data))
    }
    public func save(_ plans: [AlbumDeliveryPlan]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(plans)).write(to: fileURL, options: .atomic)
    }
    static func normalized(_ plans: [AlbumDeliveryPlan]) -> [AlbumDeliveryPlan] {
        var seen: Set<UUID> = []
        let clean = plans.map { AlbumDeliveryPlan(id: $0.id, album: $0.album, recipientName: $0.recipientName, format: $0.format, minimumRating: $0.minimumRating, dueAt: $0.dueAt, status: $0.status, sentAt: $0.sentAt) }
        return Array(clean.filter { $0.isValid && seen.insert($0.id).inserted }.prefix(100))
    }
}

@MainActor
public final class AlbumDeliveryPlanModel: ObservableObject {
    @Published public private(set) var plans: [AlbumDeliveryPlan]
    @Published public private(set) var errorMessage: String?
    private let store: AlbumDeliveryPlanStore
    public init(store: AlbumDeliveryPlanStore) {
        self.store = store
        do { plans = try store.load(); errorMessage = nil }
        catch { plans = []; errorMessage = "전달 계획을 읽을 수 없어요" }
    }
    public var summaryText: String { "전달 계획 \(plans.count)개 · 보낸 것 \(plans.filter { $0.status == .sent }.count)개" }
    public func sortedPlans() -> [AlbumDeliveryPlan] {
        plans.sorted {
            if ($0.status == .sent) != ($1.status == .sent) { return $1.status == .sent }
            if $0.dueAt != $1.dueAt { return $0.dueAt < $1.dueAt }
            return $0.id.uuidString < $1.id.uuidString
        }
    }
    @discardableResult
    public func add(album: String, recipientName: String, format: AlbumDeliveryFormat, minimumRating: Int, dueAt: Date, in library: PhotoLibrary) -> Bool {
        let plan = AlbumDeliveryPlan(album: album, recipientName: recipientName, format: format, minimumRating: minimumRating, dueAt: dueAt)
        guard plan.isValid else { errorMessage = "앨범과 받는 사람을 입력해 주세요"; return false }
        guard plans.count < 100 else { errorMessage = "전달 계획은 최대 100개까지 만들 수 있어요"; return false }
        guard !plan.deliverablePhotos(in: library).isEmpty else { errorMessage = "이 조건으로 보낼 사진이 없어요"; return false }
        return persist(plans + [plan])
    }
    @discardableResult
    public func markReady(_ id: UUID, in library: PhotoLibrary) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "전달 계획을 찾을 수 없어요"; return false }
        guard plans[index].status == .draft else { errorMessage = "준비 중인 계획만 준비 완료로 바꿀 수 있어요"; return false }
        guard !plans[index].deliverablePhotos(in: library).isEmpty else { errorMessage = "보낼 사진이 없어 준비 완료로 바꿀 수 없어요"; return false }
        var next = plans
        next[index].status = .ready
        return persist(next)
    }
    @discardableResult
    public func markSent(_ id: UUID, at date: Date = Date()) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "전달 계획을 찾을 수 없어요"; return false }
        guard plans[index].status == .ready else { errorMessage = "준비 완료인 계획만 보낸 것으로 표시할 수 있어요"; return false }
        var next = plans
        next[index].status = .sent
        next[index].sentAt = date
        return persist(next)
    }
    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = plans.filter { $0.id != id }
        guard next.count < plans.count else { errorMessage = "지울 전달 계획을 찾을 수 없어요"; return false }
        return persist(next)
    }
    private func persist(_ next: [AlbumDeliveryPlan]) -> Bool {
        do { try store.save(next); plans = AlbumDeliveryPlanStore.normalized(next); errorMessage = nil; return true }
        catch { errorMessage = "전달 계획을 저장할 수 없어요"; return false }
    }
}

public struct AlbumDeliveryPlanView: View {
    @ObservedObject private var model: AlbumDeliveryPlanModel
    public let library: PhotoLibrary
    @State private var album = ""
    @State private var recipientName = ""
    @State private var format = AlbumDeliveryFormat.edited
    @State private var minimumRating = 0
    public init(model: AlbumDeliveryPlanModel, library: PhotoLibrary) { self.model = model; self.library = library }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("앨범 전달 계획").font(.headline)
            Picker("앨범", selection: $album) {
                Text("앨범을 골라 주세요").tag("")
                ForEach(library.albums, id: \.self) { Text($0).tag($0) }
            }
            TextField("받는 사람", text: $recipientName)
            Picker("형식", selection: $format) {
                ForEach(AlbumDeliveryFormat.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            Stepper("별점 \(minimumRating) 이상만", value: $minimumRating, in: 0...5)
            Button("전달 계획 저장하기") {
                model.add(album: album, recipientName: recipientName, format: format, minimumRating: minimumRating, dueAt: Date().addingTimeInterval(604800), in: library)
            }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.plans.isEmpty {
                Text("아직 전달 계획이 없어요").foregroundStyle(.secondary)
            } else {
                List(model.sortedPlans()) { plan in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(plan.summaryText(in: library))
                        Text(plan.isOverdue() ? "기한이 지났어요" : "기한 \(plan.dueAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button("준비 완료") { model.markReady(plan.id, in: library) }
                            Button("보냈어요") { model.markSent(plan.id) }
                            Button("삭제", role: .destructive) { model.delete(plan.id) }
                        }.font(.caption)
                    }
                    .accessibilityLabel(AccessibilityText.bounded(plan.summaryText(in: library)))
                }
            }
        }
    }
}
