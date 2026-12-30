import Foundation
import SwiftUI

public enum AlbumMusicPlanError: Error, Equatable {
    case emptyAlbumTitle
    case missingItem
    case alreadyDone
}

public struct AlbumMusicPlanItem: Codable, Equatable, Identifiable {
    public let id: UUID
    public var title: String
    public var isDone: Bool
    public init(id: UUID = UUID(), title: String, isDone: Bool = false) {
        self.id = id
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.isDone = isDone
    }
}

public struct AlbumMusicPlan: Codable, Equatable {
    public static let suggestedTitles = ["공연 전경", "악기 클로즈업", "관객 반응"]
    public var albumTitle: String
    public private(set) var items: [AlbumMusicPlanItem]
    public init(albumTitle: String, items: [AlbumMusicPlanItem] = []) {
        self.albumTitle = albumTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        self.items = items.filter { !$0.title.isEmpty }
    }
    public var progressText: String { "\(items.filter { $0.isDone }.count)/\(items.count)" }
    public var isComplete: Bool { !items.isEmpty && items.allSatisfy { $0.isDone } }
    public var remainingTitles: [String] { items.filter { !$0.isDone }.map(\.title) }
    public mutating func add(_ title: String) throws {
        guard !albumTitle.isEmpty else { throw AlbumMusicPlanError.emptyAlbumTitle }
        let item = AlbumMusicPlanItem(title: title)
        guard !item.title.isEmpty else { throw AlbumMusicPlanError.missingItem }
        items.append(item)
    }
    public mutating func addSuggested() throws {
        guard !albumTitle.isEmpty else { throw AlbumMusicPlanError.emptyAlbumTitle }
        for title in Self.suggestedTitles where !items.contains(where: { $0.title == title }) {
            items.append(AlbumMusicPlanItem(title: title))
        }
    }
    public mutating func complete(id: UUID) throws {
        guard let index = items.firstIndex(where: { $0.id == id }) else { throw AlbumMusicPlanError.missingItem }
        guard !items[index].isDone else { throw AlbumMusicPlanError.alreadyDone }
        items[index].isDone = true
    }
    public mutating func remove(id: UUID) throws {
        guard let index = items.firstIndex(where: { $0.id == id }) else { throw AlbumMusicPlanError.missingItem }
        items.remove(at: index)
    }
    public func encoded() throws -> Data { try JSONEncoder().encode(self) }
    public static func decoded(_ data: Data) throws -> AlbumMusicPlan { try JSONDecoder().decode(AlbumMusicPlan.self, from: data) }
    public func save(to defaults: UserDefaults, key: String) throws { defaults.set(try encoded(), forKey: key) }
    public static func load(from defaults: UserDefaults, key: String) throws -> AlbumMusicPlan? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try decoded(data)
    }
}

public struct AlbumMusicPlanView: View {
    @State private var plan: AlbumMusicPlan
    @State private var draft = ""
    @State private var errorMessage: String?
    public init(plan: AlbumMusicPlan) { _plan = State(initialValue: plan) }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(plan.albumTitle.isEmpty ? "음악" : plan.albumTitle).font(.headline)
            Text(plan.progressText).foregroundStyle(.secondary)
            HStack {
                TextField("새 항목", text: $draft)
                Button("추가") {
                    do { try plan.add(draft); draft = ""; errorMessage = nil } catch { errorMessage = "항목을 추가할 수 없어요" }
                }
                Button("추천") {
                    do { try plan.addSuggested(); errorMessage = nil } catch { errorMessage = "추천 항목을 추가할 수 없어요" }
                }
            }
            if let errorMessage { Text(errorMessage).foregroundStyle(.red) }
            List(plan.items) { item in
                HStack {
                    Text(item.title)
                    Spacer()
                    Button(item.isDone ? "완료" : "완료하기") {
                        do { try plan.complete(id: item.id); errorMessage = nil } catch { errorMessage = "완료로 표시할 수 없어요" }
                    }.disabled(item.isDone)
                }
            }
        }.padding()
    }
}
