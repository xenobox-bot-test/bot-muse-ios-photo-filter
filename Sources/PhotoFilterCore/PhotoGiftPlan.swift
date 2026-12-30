import Foundation
import SwiftUI

public enum PhotoGiftStatus: String, Codable, CaseIterable, Sendable {
    case preparing
    case ready
    case given
    public var title: String {
        switch self {
        case .preparing: return "준비 중"
        case .ready: return "준비 완료"
        case .given: return "전달 완료"
        }
    }
}

public struct PhotoGiftPlan: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var album: String
    public var recipient: String
    public var occasion: String
    public var maximumPhotos: Int
    public var minimumRating: Int
    public var giftDate: Date
    public var status: PhotoGiftStatus
    public var givenAt: Date?

    public init(id: UUID = UUID(), album: String, recipient: String, occasion: String, maximumPhotos: Int = 10, minimumRating: Int = 4, giftDate: Date, status: PhotoGiftStatus = .preparing, givenAt: Date? = nil) {
        self.id = id
        self.album = String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.recipient = String(recipient.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.occasion = String(occasion.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.maximumPhotos = min(50, max(1, maximumPhotos))
        self.minimumRating = min(5, max(0, minimumRating))
        self.giftDate = giftDate
        self.status = status
        self.givenAt = givenAt
    }

    public var isValid: Bool { !album.isEmpty && !recipient.isEmpty && !occasion.isEmpty }
    public func selectedPhotos(in library: PhotoLibrary) -> [PhotoItem] {
        let eligible = library.photos(album: album, tag: nil, includeArchived: false).filter { $0.rating >= minimumRating }
        let sorted = eligible.sorted {
            if $0.isPinned != $1.isPinned { return $0.isPinned }
            if $0.rating != $1.rating { return $0.rating > $1.rating }
            return $0.id.uuidString < $1.id.uuidString
        }
        return Array(sorted.prefix(maximumPhotos))
    }
    public func isGiftDateSoon(at date: Date = Date()) -> Bool {
        status != .given && giftDate >= date && giftDate.timeIntervalSince(date) <= 604800
    }
    public func summaryText(in library: PhotoLibrary) -> String {
        "\(recipient) · \(occasion) · 사진 \(selectedPhotos(in: library).count)/\(maximumPhotos)장 · \(status.title)"
    }
}

public struct PhotoGiftPlanStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }
    public func load() throws -> [PhotoGiftPlan] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([PhotoGiftPlan].self, from: data))
    }
    public func save(_ plans: [PhotoGiftPlan]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(plans)).write(to: fileURL, options: .atomic)
    }
    static func normalized(_ plans: [PhotoGiftPlan]) -> [PhotoGiftPlan] {
        var seen: Set<UUID> = []
        let clean = plans.map { PhotoGiftPlan(id: $0.id, album: $0.album, recipient: $0.recipient, occasion: $0.occasion, maximumPhotos: $0.maximumPhotos, minimumRating: $0.minimumRating, giftDate: $0.giftDate, status: $0.status, givenAt: $0.givenAt) }
        return Array(clean.filter { $0.isValid && seen.insert($0.id).inserted }.prefix(100))
    }
}

@MainActor
public final class PhotoGiftPlanModel: ObservableObject {
    @Published public private(set) var plans: [PhotoGiftPlan]
    @Published public private(set) var errorMessage: String?
    private let store: PhotoGiftPlanStore
    public init(store: PhotoGiftPlanStore) {
        self.store = store
        do { plans = try store.load(); errorMessage = nil }
        catch { plans = []; errorMessage = "사진 선물 계획을 읽을 수 없어요" }
    }
    public var summaryText: String { "사진 선물 \(plans.count)개 · 준비 완료 \(plans.filter { $0.status == .ready }.count)개" }
    public func sortedPlans() -> [PhotoGiftPlan] {
        plans.sorted {
            if ($0.status == .given) != ($1.status == .given) { return $1.status == .given }
            if $0.giftDate != $1.giftDate { return $0.giftDate < $1.giftDate }
            return $0.id.uuidString < $1.id.uuidString
        }
    }
    @discardableResult
    public func add(album: String, recipient: String, occasion: String, maximumPhotos: Int, minimumRating: Int, giftDate: Date, in library: PhotoLibrary) -> Bool {
        let plan = PhotoGiftPlan(album: album, recipient: recipient, occasion: occasion, maximumPhotos: maximumPhotos, minimumRating: minimumRating, giftDate: giftDate)
        guard plan.isValid else { errorMessage = "앨범, 받는 사람, 기념일을 입력해 주세요"; return false }
        guard plans.count < 100 else { errorMessage = "사진 선물 계획은 최대 100개까지 만들 수 있어요"; return false }
        guard !plan.selectedPhotos(in: library).isEmpty else { errorMessage = "이 조건으로 선물할 사진이 없어요"; return false }
        return persist(plans + [plan])
    }
    @discardableResult
    public func markReady(_ id: UUID, in library: PhotoLibrary) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "선물 계획을 찾을 수 없어요"; return false }
        guard plans[index].status == .preparing else { errorMessage = "준비 중인 계획만 준비 완료로 표시할 수 있어요"; return false }
        guard plans[index].selectedPhotos(in: library).count >= 3 else { errorMessage = "선물 사진이 세 장은 있어야 준비 완료로 표시할 수 있어요"; return false }
        var next = plans
        next[index].status = .ready
        return persist(next)
    }
    @discardableResult
    public func markGiven(_ id: UUID, at date: Date = Date()) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "선물 계획을 찾을 수 없어요"; return false }
        guard plans[index].status == .ready else { errorMessage = "준비 완료된 선물만 전달 완료로 표시할 수 있어요"; return false }
        var next = plans
        next[index].status = .given
        next[index].givenAt = date
        return persist(next)
    }
    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = plans.filter { $0.id != id }
        guard next.count < plans.count else { errorMessage = "지울 선물 계획을 찾을 수 없어요"; return false }
        return persist(next)
    }
    private func persist(_ next: [PhotoGiftPlan]) -> Bool {
        do { try store.save(next); plans = PhotoGiftPlanStore.normalized(next); errorMessage = nil; return true }
        catch { errorMessage = "사진 선물 계획을 저장할 수 없어요"; return false }
    }
}

public struct PhotoGiftPlanView: View {
    @ObservedObject private var model: PhotoGiftPlanModel
    public let library: PhotoLibrary
    @State private var album = ""
    @State private var recipient = ""
    @State private var occasion = ""
    @State private var maximumPhotos = 10
    @State private var minimumRating = 4
    public init(model: PhotoGiftPlanModel, library: PhotoLibrary) { self.model = model; self.library = library }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("사진 선물 계획").font(.headline)
            Picker("앨범", selection: $album) {
                Text("앨범을 골라 주세요").tag("")
                ForEach(library.albums, id: \.self) { Text($0).tag($0) }
            }
            TextField("받는 사람", text: $recipient)
            TextField("기념일", text: $occasion)
            Stepper("최대 \(maximumPhotos)장", value: $maximumPhotos, in: 1...50)
            Stepper("별점 \(minimumRating) 이상만", value: $minimumRating, in: 0...5)
            Button("선물 계획 저장하기") {
                model.add(album: album, recipient: recipient, occasion: occasion, maximumPhotos: maximumPhotos, minimumRating: minimumRating, giftDate: Date().addingTimeInterval(1209600), in: library)
            }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.plans.isEmpty {
                Text("아직 선물 계획이 없어요").foregroundStyle(.secondary)
            } else {
                List(model.sortedPlans()) { plan in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(plan.summaryText(in: library))
                        Text(plan.isGiftDateSoon() ? "일주일 안에 선물해요" : "선물하는 날 \(plan.giftDate.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button("준비 완료") { model.markReady(plan.id, in: library) }
                            Button("전달 완료") { model.markGiven(plan.id) }
                            Button("삭제", role: .destructive) { model.delete(plan.id) }
                        }.font(.caption)
                    }
                    .accessibilityLabel(AccessibilityText.bounded(plan.summaryText(in: library)))
                }
            }
        }
    }
}
