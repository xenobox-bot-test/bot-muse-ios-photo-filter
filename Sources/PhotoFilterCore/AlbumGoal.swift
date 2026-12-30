import Foundation
import SwiftUI

public struct AlbumGoal: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var album: String
    public var targetPhotoCount: Int
    public var minimumAverageRating: Double
    public var dueAt: Date
    public var isCompleted: Bool

    public init(id: UUID = UUID(), album: String, targetPhotoCount: Int, minimumAverageRating: Double = 0, dueAt: Date, isCompleted: Bool = false) {
        self.id = id
        self.album = String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.targetPhotoCount = min(1000, max(1, targetPhotoCount))
        self.minimumAverageRating = min(5, max(0, minimumAverageRating.isFinite ? minimumAverageRating : 0))
        self.dueAt = dueAt
        self.isCompleted = isCompleted
    }

    public var isValid: Bool { !album.isEmpty }

    public func progress(in library: PhotoLibrary) -> (count: Int, averageRating: Double, fraction: Double) {
        let photos = library.photos(album: album, tag: nil, includeArchived: false)
        let average = photos.isEmpty ? 0 : Double(photos.map(\.rating).reduce(0, +)) / Double(photos.count)
        let target = min(1000, max(1, targetPhotoCount))
        return (photos.count, average, min(1, max(0, Double(photos.count) / Double(target))))
    }

    public func isReadyToComplete(in library: PhotoLibrary) -> Bool {
        let value = progress(in: library)
        return value.count >= min(1000, max(1, targetPhotoCount)) && value.averageRating >= minimumAverageRating
    }

    public func summaryText(in library: PhotoLibrary) -> String {
        let value = progress(in: library)
        return "\(album) · \(value.count)/\(targetPhotoCount)장 · 평균 별점 \(String(format: "%.1f", value.averageRating))\(isCompleted ? " · 완료" : "")"
    }
}

public struct AlbumGoalStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }
    public func load() throws -> [AlbumGoal] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([AlbumGoal].self, from: data))
    }
    public func save(_ goals: [AlbumGoal]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(goals)).write(to: fileURL, options: .atomic)
    }
    static func normalized(_ goals: [AlbumGoal]) -> [AlbumGoal] {
        var seenIDs: Set<UUID> = []
        var seenAlbums: Set<String> = []
        let clean = goals.map { AlbumGoal(id: $0.id, album: $0.album, targetPhotoCount: $0.targetPhotoCount, minimumAverageRating: $0.minimumAverageRating, dueAt: $0.dueAt, isCompleted: $0.isCompleted) }
        return Array(clean.filter { $0.isValid && seenIDs.insert($0.id).inserted && seenAlbums.insert($0.album.lowercased()).inserted }.prefix(100))
    }
}

@MainActor
public final class AlbumGoalModel: ObservableObject {
    @Published public private(set) var goals: [AlbumGoal]
    @Published public private(set) var errorMessage: String?
    private let store: AlbumGoalStore
    public init(store: AlbumGoalStore) {
        self.store = store
        do { goals = try store.load(); errorMessage = nil }
        catch { goals = []; errorMessage = "앨범 목표를 읽을 수 없어요" }
    }
    public var summaryText: String { "앨범 목표 \(goals.count)개 · 완료 \(goals.filter(\.isCompleted).count)개" }

    @discardableResult
    public func add(album: String, targetPhotoCount: Int, minimumAverageRating: Double, dueAt: Date) -> Bool {
        let goal = AlbumGoal(album: album, targetPhotoCount: targetPhotoCount, minimumAverageRating: minimumAverageRating, dueAt: dueAt)
        guard goal.isValid else { errorMessage = "앨범을 입력해 주세요"; return false }
        guard goals.count < 100 else { errorMessage = "앨범 목표는 최대 100개까지 만들 수 있어요"; return false }
        guard !goals.contains(where: { $0.album.localizedCaseInsensitiveCompare(goal.album) == .orderedSame }) else {
            errorMessage = "이 앨범의 목표가 이미 있어요"; return false
        }
        return persist(goals + [goal])
    }

    @discardableResult
    public func complete(_ id: UUID, in library: PhotoLibrary) -> Bool {
        guard let index = goals.firstIndex(where: { $0.id == id }) else { errorMessage = "앨범 목표를 찾을 수 없어요"; return false }
        guard !goals[index].isCompleted else { errorMessage = "이미 완료한 앨범 목표예요"; return false }
        guard goals[index].isReadyToComplete(in: library) else { errorMessage = "아직 목표 장수와 평균 별점에 닿지 않았어요"; return false }
        var next = goals
        next[index].isCompleted = true
        return persist(next)
    }

    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = goals.filter { $0.id != id }
        guard next.count < goals.count else { errorMessage = "지울 앨범 목표를 찾을 수 없어요"; return false }
        return persist(next)
    }

    private func persist(_ next: [AlbumGoal]) -> Bool {
        do { try store.save(next); goals = AlbumGoalStore.normalized(next); errorMessage = nil; return true }
        catch { errorMessage = "앨범 목표를 저장할 수 없어요"; return false }
    }
}

public struct AlbumGoalView: View {
    @ObservedObject private var model: AlbumGoalModel
    public let library: PhotoLibrary
    @State private var album = ""
    @State private var target = 10
    @State private var rating = 0.0
    public init(model: AlbumGoalModel, library: PhotoLibrary) { self.model = model; self.library = library }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("앨범 목표").font(.headline)
            Picker("앨범", selection: $album) {
                Text("앨범을 골라 주세요").tag("")
                ForEach(library.albums, id: \.self) { Text($0).tag($0) }
            }
            Stepper("목표 \(target)장", value: $target, in: 1...1000)
            Stepper("평균 별점 \(String(format: "%.1f", rating)) 이상", value: $rating, in: 0...5, step: 0.5)
            Button("목표 저장하기") { model.add(album: album, targetPhotoCount: target, minimumAverageRating: rating, dueAt: Date().addingTimeInterval(604800)) }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.goals.isEmpty {
                Text("아직 앨범 목표가 없어요").foregroundStyle(.secondary)
            } else {
                List(model.goals) { goal in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(goal.summaryText(in: library))
                        ProgressView(value: goal.progress(in: library).fraction)
                        HStack {
                            Button("완료로 표시") { model.complete(goal.id, in: library) }
                            Button("삭제", role: .destructive) { model.delete(goal.id) }
                        }.font(.caption)
                    }.accessibilityLabel(AccessibilityText.bounded(goal.summaryText(in: library)))
                }
            }
        }
    }
}
