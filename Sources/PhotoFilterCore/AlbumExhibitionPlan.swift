import Foundation
import SwiftUI

public enum AlbumExhibitionStatus: String, Codable, CaseIterable, Sendable {
    case draft
    case confirmed
    case held
    public var title: String {
        switch self {
        case .draft: return "준비 중"
        case .confirmed: return "확정"
        case .held: return "전시 완료"
        }
    }
}

public struct AlbumExhibitionPlan: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var album: String
    public var venue: String
    public var maximumPhotos: Int
    public var minimumRating: Int
    public var opensAt: Date
    public var status: AlbumExhibitionStatus
    public var heldAt: Date?

    public init(id: UUID = UUID(), album: String, venue: String, maximumPhotos: Int = 12, minimumRating: Int = 4, opensAt: Date, status: AlbumExhibitionStatus = .draft, heldAt: Date? = nil) {
        self.id = id
        self.album = String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.venue = String(venue.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.maximumPhotos = min(100, max(1, maximumPhotos))
        self.minimumRating = min(5, max(0, minimumRating))
        self.opensAt = opensAt
        self.status = status
        self.heldAt = heldAt
    }

    public var isValid: Bool { !album.isEmpty && !venue.isEmpty }
    public func selectedPhotos(in library: PhotoLibrary) -> [PhotoItem] {
        let eligible = library.photos(album: album, tag: nil, includeArchived: false).filter { $0.rating >= minimumRating }
        let sorted = eligible.sorted {
            if $0.isPinned != $1.isPinned { return $0.isPinned }
            if $0.rating != $1.rating { return $0.rating > $1.rating }
            return $0.id.uuidString < $1.id.uuidString
        }
        return Array(sorted.prefix(maximumPhotos))
    }
    public func isOpeningSoon(at date: Date = Date()) -> Bool {
        status == .confirmed && opensAt >= date && opensAt.timeIntervalSince(date) <= 604800
    }
    public func summaryText(in library: PhotoLibrary) -> String {
        "\(album) · \(venue) · 전시작 \(selectedPhotos(in: library).count)/\(maximumPhotos)장 · \(status.title)"
    }
}

public struct AlbumExhibitionPlanStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }
    public func load() throws -> [AlbumExhibitionPlan] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([AlbumExhibitionPlan].self, from: data))
    }
    public func save(_ plans: [AlbumExhibitionPlan]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(plans)).write(to: fileURL, options: .atomic)
    }
    static func normalized(_ plans: [AlbumExhibitionPlan]) -> [AlbumExhibitionPlan] {
        var seen: Set<UUID> = []
        let clean = plans.map { AlbumExhibitionPlan(id: $0.id, album: $0.album, venue: $0.venue, maximumPhotos: $0.maximumPhotos, minimumRating: $0.minimumRating, opensAt: $0.opensAt, status: $0.status, heldAt: $0.heldAt) }
        return Array(clean.filter { $0.isValid && seen.insert($0.id).inserted }.prefix(100))
    }
}

@MainActor
public final class AlbumExhibitionPlanModel: ObservableObject {
    @Published public private(set) var plans: [AlbumExhibitionPlan]
    @Published public private(set) var errorMessage: String?
    private let store: AlbumExhibitionPlanStore
    public init(store: AlbumExhibitionPlanStore) {
        self.store = store
        do { plans = try store.load(); errorMessage = nil }
        catch { plans = []; errorMessage = "전시 계획을 읽을 수 없어요" }
    }
    public var summaryText: String { "전시 계획 \(plans.count)개 · 확정 \(plans.filter { $0.status == .confirmed }.count)개" }
    public func sortedPlans() -> [AlbumExhibitionPlan] {
        plans.sorted {
            if ($0.status == .held) != ($1.status == .held) { return $1.status == .held }
            if $0.opensAt != $1.opensAt { return $0.opensAt < $1.opensAt }
            return $0.id.uuidString < $1.id.uuidString
        }
    }
    @discardableResult
    public func add(album: String, venue: String, maximumPhotos: Int, minimumRating: Int, opensAt: Date, in library: PhotoLibrary) -> Bool {
        let plan = AlbumExhibitionPlan(album: album, venue: venue, maximumPhotos: maximumPhotos, minimumRating: minimumRating, opensAt: opensAt)
        guard plan.isValid else { errorMessage = "앨범과 전시 장소를 입력해 주세요"; return false }
        guard plans.count < 100 else { errorMessage = "전시 계획은 최대 100개까지 만들 수 있어요"; return false }
        guard !plan.selectedPhotos(in: library).isEmpty else { errorMessage = "이 조건으로 전시할 사진이 없어요"; return false }
        return persist(plans + [plan])
    }
    @discardableResult
    public func confirm(_ id: UUID, in library: PhotoLibrary) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "전시 계획을 찾을 수 없어요"; return false }
        guard plans[index].status == .draft else { errorMessage = "준비 중인 계획만 확정할 수 있어요"; return false }
        guard plans[index].selectedPhotos(in: library).count >= 3 else { errorMessage = "전시작이 세 장은 있어야 확정할 수 있어요"; return false }
        var next = plans
        next[index].status = .confirmed
        return persist(next)
    }
    @discardableResult
    public func markHeld(_ id: UUID, at date: Date = Date()) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "전시 계획을 찾을 수 없어요"; return false }
        guard plans[index].status == .confirmed else { errorMessage = "확정된 계획만 전시 완료로 표시할 수 있어요"; return false }
        var next = plans
        next[index].status = .held
        next[index].heldAt = date
        return persist(next)
    }
    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = plans.filter { $0.id != id }
        guard next.count < plans.count else { errorMessage = "지울 전시 계획을 찾을 수 없어요"; return false }
        return persist(next)
    }
    private func persist(_ next: [AlbumExhibitionPlan]) -> Bool {
        do { try store.save(next); plans = AlbumExhibitionPlanStore.normalized(next); errorMessage = nil; return true }
        catch { errorMessage = "전시 계획을 저장할 수 없어요"; return false }
    }
}

public struct AlbumExhibitionPlanView: View {
    @ObservedObject private var model: AlbumExhibitionPlanModel
    public let library: PhotoLibrary
    @State private var album = ""
    @State private var venue = ""
    @State private var maximumPhotos = 12
    @State private var minimumRating = 4
    public init(model: AlbumExhibitionPlanModel, library: PhotoLibrary) { self.model = model; self.library = library }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("앨범 전시 계획").font(.headline)
            Picker("앨범", selection: $album) {
                Text("앨범을 골라 주세요").tag("")
                ForEach(library.albums, id: \.self) { Text($0).tag($0) }
            }
            TextField("전시 장소", text: $venue)
            Stepper("최대 \(maximumPhotos)장", value: $maximumPhotos, in: 1...100)
            Stepper("별점 \(minimumRating) 이상만", value: $minimumRating, in: 0...5)
            Button("전시 계획 저장하기") {
                model.add(album: album, venue: venue, maximumPhotos: maximumPhotos, minimumRating: minimumRating, opensAt: Date().addingTimeInterval(1209600), in: library)
            }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.plans.isEmpty {
                Text("아직 전시 계획이 없어요").foregroundStyle(.secondary)
            } else {
                List(model.sortedPlans()) { plan in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(plan.summaryText(in: library))
                        Text(plan.isOpeningSoon() ? "일주일 안에 열려요" : "여는 날 \(plan.opensAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button("확정") { model.confirm(plan.id, in: library) }
                            Button("전시 완료") { model.markHeld(plan.id) }
                            Button("삭제", role: .destructive) { model.delete(plan.id) }
                        }.font(.caption)
                    }
                    .accessibilityLabel(AccessibilityText.bounded(plan.summaryText(in: library)))
                }
            }
        }
    }
}
