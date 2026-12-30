import Foundation
import SwiftUI

public enum AlbumCalendarStatus: String, Codable, CaseIterable, Sendable {
    case planned
    case inProgress
    case completed
    public var title: String {
        switch self {
        case .planned: return "계획 중"
        case .inProgress: return "달력 중"
        case .completed: return "달력 완료"
        }
    }
}

public struct AlbumCalendarPlan: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var album: String
    public var maximumRating: Int
    public var targetCount: Int
    public var reviewedCount: Int
    public var dueDate: Date
    public var status: AlbumCalendarStatus
    public var completedAt: Date?

    public init(id: UUID = UUID(), album: String, maximumRating: Int = 2, targetCount: Int = 20, reviewedCount: Int = 0, dueDate: Date, status: AlbumCalendarStatus = .planned, completedAt: Date? = nil) {
        self.id = id
        self.album = String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.maximumRating = min(5, max(0, maximumRating))
        self.targetCount = min(500, max(1, targetCount))
        self.reviewedCount = min(500, max(0, reviewedCount))
        self.dueDate = dueDate
        self.status = status
        self.completedAt = completedAt
    }

    public var isValid: Bool { !album.isEmpty }
    public func candidatePhotos(in library: PhotoLibrary) -> [PhotoItem] {
        let eligible = library.photos(album: album, tag: nil, includeArchived: false).filter { $0.rating <= maximumRating && !$0.isPinned }
        let sorted = eligible.sorted {
            if $0.rating != $1.rating { return $0.rating < $1.rating }
            return $0.id.uuidString < $1.id.uuidString
        }
        return Array(sorted.prefix(targetCount))
    }
    public func remainingCount(in library: PhotoLibrary) -> Int {
        max(0, candidatePhotos(in: library).count - reviewedCount)
    }
    public func isDueSoon(at date: Date = Date()) -> Bool {
        status != .completed && dueDate >= date && dueDate.timeIntervalSince(date) <= 604800
    }
    public func summaryText(in library: PhotoLibrary) -> String {
        "\(album) · 달력 후보 \(candidatePhotos(in: library).count)장 · 검토 \(reviewedCount)장 · \(status.title)"
    }
}

public struct AlbumCalendarPlanStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }
    public func load() throws -> [AlbumCalendarPlan] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([AlbumCalendarPlan].self, from: data))
    }
    public func save(_ plans: [AlbumCalendarPlan]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(plans)).write(to: fileURL, options: .atomic)
    }
    static func normalized(_ plans: [AlbumCalendarPlan]) -> [AlbumCalendarPlan] {
        var seen: Set<UUID> = []
        let clean = plans.map { AlbumCalendarPlan(id: $0.id, album: $0.album, maximumRating: $0.maximumRating, targetCount: $0.targetCount, reviewedCount: $0.reviewedCount, dueDate: $0.dueDate, status: $0.status, completedAt: $0.completedAt) }
        return Array(clean.filter { $0.isValid && seen.insert($0.id).inserted }.prefix(100))
    }
}

@MainActor
public final class AlbumCalendarPlanModel: ObservableObject {
    @Published public private(set) var plans: [AlbumCalendarPlan]
    @Published public private(set) var errorMessage: String?
    private let store: AlbumCalendarPlanStore
    public init(store: AlbumCalendarPlanStore) {
        self.store = store
        do { plans = try store.load(); errorMessage = nil }
        catch { plans = []; errorMessage = "사진 달력 계획을 읽을 수 없어요" }
    }
    public var summaryText: String { "사진 달력 \(plans.count)개 · 달력 중 \(plans.filter { $0.status == .inProgress }.count)개" }
    public func sortedPlans() -> [AlbumCalendarPlan] {
        plans.sorted {
            if ($0.status == .completed) != ($1.status == .completed) { return $1.status == .completed }
            if $0.dueDate != $1.dueDate { return $0.dueDate < $1.dueDate }
            return $0.id.uuidString < $1.id.uuidString
        }
    }
    @discardableResult
    public func add(album: String, maximumRating: Int, targetCount: Int, dueDate: Date, in library: PhotoLibrary) -> Bool {
        let plan = AlbumCalendarPlan(album: album, maximumRating: maximumRating, targetCount: targetCount, dueDate: dueDate)
        guard plan.isValid else { errorMessage = "앨범을 골라 주세요"; return false }
        guard plans.count < 100 else { errorMessage = "사진 달력 계획은 최대 100개까지 만들 수 있어요"; return false }
        guard !plan.candidatePhotos(in: library).isEmpty else { errorMessage = "이 조건으로 달력할 사진이 없어요"; return false }
        return persist(plans + [plan])
    }
    @discardableResult
    public func start(_ id: UUID) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "달력 계획을 찾을 수 없어요"; return false }
        guard plans[index].status == .planned else { errorMessage = "계획 중인 달력만 시작할 수 있어요"; return false }
        var next = plans
        next[index].status = .inProgress
        return persist(next)
    }
    @discardableResult
    public func recordReviewed(_ id: UUID, count: Int, in library: PhotoLibrary) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "달력 계획을 찾을 수 없어요"; return false }
        guard plans[index].status == .inProgress else { errorMessage = "달력 중인 계획만 검토를 기록할 수 있어요"; return false }
        guard count > 0 else { errorMessage = "검토한 장수를 입력해 주세요"; return false }
        var next = plans
        let candidateCount = next[index].candidatePhotos(in: library).count
        next[index].reviewedCount = min(candidateCount, next[index].reviewedCount + min(count, candidateCount))
        return persist(next)
    }
    @discardableResult
    public func complete(_ id: UUID, in library: PhotoLibrary, at date: Date = Date()) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "달력 계획을 찾을 수 없어요"; return false }
        guard plans[index].status == .inProgress else { errorMessage = "달력 중인 계획만 완료할 수 있어요"; return false }
        guard plans[index].remainingCount(in: library) == 0 else { errorMessage = "아직 검토하지 않은 후보가 남아 있어요"; return false }
        var next = plans
        next[index].status = .completed
        next[index].completedAt = date
        return persist(next)
    }
    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = plans.filter { $0.id != id }
        guard next.count < plans.count else { errorMessage = "지울 달력 계획을 찾을 수 없어요"; return false }
        return persist(next)
    }
    private func persist(_ next: [AlbumCalendarPlan]) -> Bool {
        do { try store.save(next); plans = AlbumCalendarPlanStore.normalized(next); errorMessage = nil; return true }
        catch { errorMessage = "사진 달력 계획을 저장할 수 없어요"; return false }
    }
}

public struct AlbumCalendarPlanView: View {
    @ObservedObject private var model: AlbumCalendarPlanModel
    public let library: PhotoLibrary
    @State private var album = ""
    @State private var maximumRating = 2
    @State private var targetCount = 20
    public init(model: AlbumCalendarPlanModel, library: PhotoLibrary) { self.model = model; self.library = library }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("사진 달력 계획").font(.headline)
            Picker("앨범", selection: $album) {
                Text("앨범을 골라 주세요").tag("")
                ForEach(library.albums, id: \.self) { Text($0).tag($0) }
            }
            Stepper("별점 \(maximumRating) 이하만", value: $maximumRating, in: 0...5)
            Stepper("최대 \(targetCount)장", value: $targetCount, in: 1...500)
            Button("달력 계획 저장하기") {
                model.add(album: album, maximumRating: maximumRating, targetCount: targetCount, dueDate: Date().addingTimeInterval(1209600), in: library)
            }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.plans.isEmpty {
                Text("아직 달력 계획이 없어요").foregroundStyle(.secondary)
            } else {
                List(model.sortedPlans()) { plan in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(plan.summaryText(in: library))
                        Text(plan.isDueSoon() ? "일주일 안에 달력해요" : "남은 후보 \(plan.remainingCount(in: library))장")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button("시작") { model.start(plan.id) }
                            Button("다섯 장 검토") { model.recordReviewed(plan.id, count: 5, in: library) }
                            Button("완료") { model.complete(plan.id, in: library) }
                            Button("삭제", role: .destructive) { model.delete(plan.id) }
                        }.font(.caption)
                    }
                    .accessibilityLabel(AccessibilityText.bounded(plan.summaryText(in: library)))
                }
            }
        }
    }
}
