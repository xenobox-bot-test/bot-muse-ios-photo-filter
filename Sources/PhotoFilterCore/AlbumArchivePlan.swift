import Foundation
import SwiftUI

public enum AlbumArchiveStatus: String, Codable, CaseIterable, Sendable {
    case draft
    case active
    case restored
    public var title: String {
        switch self {
        case .draft: return "준비 중"
        case .active: return "보관 중"
        case .restored: return "복원 완료"
        }
    }
}

public struct AlbumArchivePlan: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var album: String
    public var maximumRating: Int
    public var includePinned: Bool
    public var reviewAt: Date
    public var status: AlbumArchiveStatus
    public var activatedAt: Date?

    public init(id: UUID = UUID(), album: String, maximumRating: Int = 2, includePinned: Bool = false, reviewAt: Date, status: AlbumArchiveStatus = .draft, activatedAt: Date? = nil) {
        self.id = id
        self.album = String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.maximumRating = min(5, max(0, maximumRating))
        self.includePinned = includePinned
        self.reviewAt = reviewAt
        self.status = status
        self.activatedAt = activatedAt
    }

    public var isValid: Bool { !album.isEmpty }
    public func candidates(in library: PhotoLibrary) -> [PhotoItem] {
        library.photos(album: album, tag: nil, includeArchived: false).filter {
            $0.rating <= maximumRating && (includePinned || !$0.isPinned)
        }
    }
    public func isReviewDue(at date: Date = Date()) -> Bool { status == .active && reviewAt <= date }
    public func summaryText(in library: PhotoLibrary) -> String {
        "\(album) · 보관 후보 \(candidates(in: library).count)장 · 별점 \(maximumRating) 이하 · \(status.title)"
    }
}

public struct AlbumArchivePlanStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }
    public func load() throws -> [AlbumArchivePlan] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([AlbumArchivePlan].self, from: data))
    }
    public func save(_ plans: [AlbumArchivePlan]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(plans)).write(to: fileURL, options: .atomic)
    }
    static func normalized(_ plans: [AlbumArchivePlan]) -> [AlbumArchivePlan] {
        var seen: Set<UUID> = []
        let clean = plans.map { AlbumArchivePlan(id: $0.id, album: $0.album, maximumRating: $0.maximumRating, includePinned: $0.includePinned, reviewAt: $0.reviewAt, status: $0.status, activatedAt: $0.activatedAt) }
        return Array(clean.filter { $0.isValid && seen.insert($0.id).inserted }.prefix(100))
    }
}

@MainActor
public final class AlbumArchivePlanModel: ObservableObject {
    @Published public private(set) var plans: [AlbumArchivePlan]
    @Published public private(set) var errorMessage: String?
    private let store: AlbumArchivePlanStore
    public init(store: AlbumArchivePlanStore) {
        self.store = store
        do { plans = try store.load(); errorMessage = nil }
        catch { plans = []; errorMessage = "보관 계획을 읽을 수 없어요" }
    }
    public var summaryText: String { "보관 계획 \(plans.count)개 · 보관 중 \(plans.filter { $0.status == .active }.count)개" }
    public func sortedPlans() -> [AlbumArchivePlan] {
        plans.sorted {
            if ($0.status == .restored) != ($1.status == .restored) { return $1.status == .restored }
            if $0.reviewAt != $1.reviewAt { return $0.reviewAt < $1.reviewAt }
            return $0.id.uuidString < $1.id.uuidString
        }
    }
    @discardableResult
    public func add(album: String, maximumRating: Int, includePinned: Bool, reviewAt: Date, in library: PhotoLibrary) -> Bool {
        let plan = AlbumArchivePlan(album: album, maximumRating: maximumRating, includePinned: includePinned, reviewAt: reviewAt)
        guard plan.isValid else { errorMessage = "앨범을 입력해 주세요"; return false }
        guard plans.count < 100 else { errorMessage = "보관 계획은 최대 100개까지 만들 수 있어요"; return false }
        guard !plan.candidates(in: library).isEmpty else { errorMessage = "이 조건으로 보관할 사진이 없어요"; return false }
        return persist(plans + [plan])
    }
    @discardableResult
    public func activate(_ id: UUID, at date: Date = Date(), in library: PhotoLibrary) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "보관 계획을 찾을 수 없어요"; return false }
        guard plans[index].status == .draft else { errorMessage = "준비 중인 계획만 보관을 시작할 수 있어요"; return false }
        guard !plans[index].candidates(in: library).isEmpty else { errorMessage = "보관할 사진이 없어 시작할 수 없어요"; return false }
        var next = plans
        next[index].status = .active
        next[index].activatedAt = date
        return persist(next)
    }
    @discardableResult
    public func restore(_ id: UUID) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "보관 계획을 찾을 수 없어요"; return false }
        guard plans[index].status == .active else { errorMessage = "보관 중인 계획만 복원할 수 있어요"; return false }
        var next = plans
        next[index].status = .restored
        return persist(next)
    }
    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = plans.filter { $0.id != id }
        guard next.count < plans.count else { errorMessage = "지울 보관 계획을 찾을 수 없어요"; return false }
        return persist(next)
    }
    private func persist(_ next: [AlbumArchivePlan]) -> Bool {
        do { try store.save(next); plans = AlbumArchivePlanStore.normalized(next); errorMessage = nil; return true }
        catch { errorMessage = "보관 계획을 저장할 수 없어요"; return false }
    }
}

public struct AlbumArchivePlanView: View {
    @ObservedObject private var model: AlbumArchivePlanModel
    public let library: PhotoLibrary
    @State private var album = ""
    @State private var maximumRating = 2
    @State private var includePinned = false
    public init(model: AlbumArchivePlanModel, library: PhotoLibrary) { self.model = model; self.library = library }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("앨범 보관 계획").font(.headline)
            Picker("앨범", selection: $album) {
                Text("앨범을 골라 주세요").tag("")
                ForEach(library.albums, id: \.self) { Text($0).tag($0) }
            }
            Stepper("별점 \(maximumRating) 이하만", value: $maximumRating, in: 0...5)
            Toggle("고정한 사진도 포함", isOn: $includePinned)
            Button("보관 계획 저장하기") {
                model.add(album: album, maximumRating: maximumRating, includePinned: includePinned, reviewAt: Date().addingTimeInterval(2592000), in: library)
            }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.plans.isEmpty {
                Text("아직 보관 계획이 없어요").foregroundStyle(.secondary)
            } else {
                List(model.sortedPlans()) { plan in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(plan.summaryText(in: library))
                        Text(plan.isReviewDue() ? "다시 볼 때가 됐어요" : "다시 볼 날 \(plan.reviewAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button("보관 시작") { model.activate(plan.id, in: library) }
                            Button("복원") { model.restore(plan.id) }
                            Button("삭제", role: .destructive) { model.delete(plan.id) }
                        }.font(.caption)
                    }
                    .accessibilityLabel(AccessibilityText.bounded(plan.summaryText(in: library)))
                }
            }
        }
    }
}
