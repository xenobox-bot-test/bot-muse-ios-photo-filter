import Foundation
import SwiftUI

public enum AlbumSlideshowTransition: String, Codable, CaseIterable, Sendable {
    case fade
    case slide
    case none

    public var title: String {
        switch self {
        case .fade: return "서서히 바뀌기"
        case .slide: return "밀려나기"
        case .none: return "바로 바뀌기"
        }
    }
}

public enum AlbumSlideshowOrder: String, Codable, CaseIterable, Sendable {
    case pinnedFirst
    case rating
    case title

    public var title: String {
        switch self {
        case .pinnedFirst: return "고정한 사진 먼저"
        case .rating: return "별점 높은 순"
        case .title: return "제목 순"
        }
    }
}

public struct AlbumSlideshowPlan: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var name: String
    public var album: String
    public var secondsPerPhoto: Int
    public var transition: AlbumSlideshowTransition
    public var order: AlbumSlideshowOrder
    public var minimumRating: Int
    public var updatedAt: Date

    public init(id: UUID = UUID(), name: String, album: String, secondsPerPhoto: Int = 4, transition: AlbumSlideshowTransition = .fade, order: AlbumSlideshowOrder = .pinnedFirst, minimumRating: Int = 0, updatedAt: Date = Date()) {
        self.id = id
        self.name = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.album = String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.secondsPerPhoto = min(30, max(1, secondsPerPhoto))
        self.transition = transition
        self.order = order
        self.minimumRating = min(5, max(0, minimumRating))
        self.updatedAt = updatedAt
    }

    public var isValid: Bool { !name.isEmpty && !album.isEmpty }

    public func playlist(in library: PhotoLibrary) -> [PhotoItem] {
        let photos = library.photos(album: album, tag: nil, includeArchived: false).filter { $0.rating >= minimumRating }
        switch order {
        case .pinnedFirst:
            return photos
        case .rating:
            return photos.sorted {
                if $0.rating != $1.rating { return $0.rating > $1.rating }
                return $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending
            }
        case .title:
            return photos.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
    }

    public func totalSeconds(in library: PhotoLibrary) -> Int {
        playlist(in: library).count * secondsPerPhoto
    }

    public func summaryText(in library: PhotoLibrary) -> String {
        let count = playlist(in: library).count
        return "\(name) · \(album) · \(count)장 · \(totalSeconds(in: library))초 · \(transition.title)"
    }
}

public struct AlbumSlideshowPlanStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }
    public func load() throws -> [AlbumSlideshowPlan] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([AlbumSlideshowPlan].self, from: data))
    }
    public func save(_ plans: [AlbumSlideshowPlan]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(plans)).write(to: fileURL, options: .atomic)
    }
    static func normalized(_ plans: [AlbumSlideshowPlan]) -> [AlbumSlideshowPlan] {
        var seenIDs: Set<UUID> = []
        var seenNames: Set<String> = []
        let clean = plans.map { AlbumSlideshowPlan(id: $0.id, name: $0.name, album: $0.album, secondsPerPhoto: $0.secondsPerPhoto, transition: $0.transition, order: $0.order, minimumRating: $0.minimumRating, updatedAt: $0.updatedAt) }
        return Array(clean.filter { $0.isValid && seenIDs.insert($0.id).inserted && seenNames.insert($0.name.lowercased()).inserted }.prefix(100))
    }
}

@MainActor
public final class AlbumSlideshowPlanModel: ObservableObject {
    @Published public private(set) var plans: [AlbumSlideshowPlan]
    @Published public private(set) var errorMessage: String?
    private let store: AlbumSlideshowPlanStore
    public init(store: AlbumSlideshowPlanStore) {
        self.store = store
        do { plans = try store.load(); errorMessage = nil }
        catch { plans = []; errorMessage = "슬라이드쇼 계획을 읽을 수 없어요" }
    }
    public var summaryText: String { "슬라이드쇼 계획 \(plans.count)개" }

    @discardableResult
    public func add(name: String, album: String, secondsPerPhoto: Int, transition: AlbumSlideshowTransition, order: AlbumSlideshowOrder, minimumRating: Int, in library: PhotoLibrary) -> Bool {
        let plan = AlbumSlideshowPlan(name: name, album: album, secondsPerPhoto: secondsPerPhoto, transition: transition, order: order, minimumRating: minimumRating)
        guard plan.isValid else { errorMessage = "이름과 앨범을 입력해 주세요"; return false }
        guard plans.count < 100 else { errorMessage = "슬라이드쇼 계획은 최대 100개까지 만들 수 있어요"; return false }
        guard !plans.contains(where: { $0.name.localizedCaseInsensitiveCompare(plan.name) == .orderedSame }) else {
            errorMessage = "같은 이름의 슬라이드쇼가 이미 있어요"; return false
        }
        guard !plan.playlist(in: library).isEmpty else {
            errorMessage = "이 조건으로 보여 줄 사진이 없어요"; return false
        }
        return persist(plans + [plan])
    }

    @discardableResult
    public func updateSeconds(_ id: UUID, secondsPerPhoto: Int, at date: Date = Date()) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "슬라이드쇼 계획을 찾을 수 없어요"; return false }
        var next = plans
        next[index].secondsPerPhoto = min(30, max(1, secondsPerPhoto))
        next[index].updatedAt = date
        return persist(next)
    }

    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = plans.filter { $0.id != id }
        guard next.count < plans.count else { errorMessage = "지울 슬라이드쇼 계획을 찾을 수 없어요"; return false }
        return persist(next)
    }

    private func persist(_ next: [AlbumSlideshowPlan]) -> Bool {
        do { try store.save(next); plans = AlbumSlideshowPlanStore.normalized(next); errorMessage = nil; return true }
        catch { errorMessage = "슬라이드쇼 계획을 저장할 수 없어요"; return false }
    }
}

public struct AlbumSlideshowPlanView: View {
    @ObservedObject private var model: AlbumSlideshowPlanModel
    public let library: PhotoLibrary
    @State private var name = ""
    @State private var album = ""
    @State private var secondsPerPhoto = 4
    @State private var transition = AlbumSlideshowTransition.fade
    @State private var order = AlbumSlideshowOrder.pinnedFirst
    @State private var minimumRating = 0
    public init(model: AlbumSlideshowPlanModel, library: PhotoLibrary) { self.model = model; self.library = library }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("앨범 슬라이드쇼").font(.headline)
            TextField("슬라이드쇼 이름", text: $name)
            Picker("앨범", selection: $album) {
                Text("앨범을 골라 주세요").tag("")
                ForEach(library.albums, id: \.self) { Text($0).tag($0) }
            }
            Stepper("사진 한 장에 \(secondsPerPhoto)초", value: $secondsPerPhoto, in: 1...30)
            Picker("전환", selection: $transition) {
                ForEach(AlbumSlideshowTransition.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            Picker("순서", selection: $order) {
                ForEach(AlbumSlideshowOrder.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            Stepper("별점 \(minimumRating) 이상만", value: $minimumRating, in: 0...5)
            Button("슬라이드쇼 저장하기") {
                model.add(name: name, album: album, secondsPerPhoto: secondsPerPhoto, transition: transition, order: order, minimumRating: minimumRating, in: library)
            }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.plans.isEmpty {
                Text("아직 슬라이드쇼 계획이 없어요").foregroundStyle(.secondary)
            } else {
                List(model.plans) { plan in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(plan.summaryText(in: library))
                        Text(plan.playlist(in: library).prefix(5).map(\.title).joined(separator: " → "))
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button("한 장에 3초") { model.updateSeconds(plan.id, secondsPerPhoto: 3) }
                            Button("삭제", role: .destructive) { model.delete(plan.id) }
                        }.font(.caption)
                    }
                    .accessibilityLabel(AccessibilityText.bounded(plan.summaryText(in: library)))
                }
            }
        }
    }
}
