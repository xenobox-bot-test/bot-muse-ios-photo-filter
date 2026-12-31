import Foundation
import SwiftUI

public enum AlbumRooftopPlanError: Error, Equatable {
    case emptyAlbumTitle
    case missingItem
    case alreadyDone
}

public struct AlbumRooftopPlanItem: Codable, Equatable, Identifiable {
    public let id: UUID
    public var title: String
    public var isDone: Bool
    public init(id: UUID = UUID(), title: String, isDone: Bool = false) {
        self.id = id
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.isDone = isDone
    }
}

public struct AlbumRooftopPlan: Codable, Equatable {
    public static let suggestedTitles = ["도시 스카이라인", "물탱크", "노을 하늘"]
    public var albumTitle: String
    public private(set) var items: [AlbumRooftopPlanItem]
    public init(albumTitle: String, items: [AlbumRooftopPlanItem] = []) {
        self.albumTitle = albumTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        self.items = items.filter { !$0.title.isEmpty }
    }
    public var progressText: String { "\(items.filter { $0.isDone }.count)/\(items.count)" }
    public var isComplete: Bool { !items.isEmpty && items.allSatisfy { $0.isDone } }
    public var remainingTitles: [String] { items.filter { !$0.isDone }.map(\.title) }
    public mutating func add(_ title: String) throws {
        guard !albumTitle.isEmpty else { throw AlbumRooftopPlanError.emptyAlbumTitle }
        let item = AlbumRooftopPlanItem(title: title)
        guard !item.title.isEmpty else { throw AlbumRooftopPlanError.missingItem }
        items.append(item)
    }
    public mutating func addSuggested() throws {
        guard !albumTitle.isEmpty else { throw AlbumRooftopPlanError.emptyAlbumTitle }
        for title in Self.suggestedTitles where !items.contains(where: { $0.title == title }) {
            items.append(AlbumRooftopPlanItem(title: title))
        }
    }
    public mutating func complete(id: UUID) throws {
        guard let index = items.firstIndex(where: { $0.id == id }) else { throw AlbumRooftopPlanError.missingItem }
        guard !items[index].isDone else { throw AlbumRooftopPlanError.alreadyDone }
        items[index].isDone = true
    }
    public mutating func remove(id: UUID) throws {
        guard let index = items.firstIndex(where: { $0.id == id }) else { throw AlbumRooftopPlanError.missingItem }
        items.remove(at: index)
    }
    public func encoded() throws -> Data { try JSONEncoder().encode(self) }
    public static func decoded(_ data: Data) throws -> AlbumRooftopPlan { try JSONDecoder().decode(AlbumRooftopPlan.self, from: data) }
    public func save(to defaults: UserDefaults, key: String) throws { defaults.set(try encoded(), forKey: key) }
    public static func load(from defaults: UserDefaults, key: String) throws -> AlbumRooftopPlan? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try decoded(data)
    }
}

public struct AlbumRooftopPlanView: View {
    @State private var plan: AlbumRooftopPlan
    @State private var draft = ""
    @State private var errorMessage: String?
    public init(plan: AlbumRooftopPlan) { _plan = State(initialValue: plan) }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(plan.albumTitle.isEmpty ? "옥상" : plan.albumTitle).font(.headline)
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
                    Button("삭제") {
                        do { try plan.remove(id: item.id); errorMessage = nil } catch { errorMessage = "항목을 삭제할 수 없어요" }
                    }
                }
            }
        }.padding()
    }
}
