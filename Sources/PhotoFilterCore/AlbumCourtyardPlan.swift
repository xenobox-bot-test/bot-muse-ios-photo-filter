import Foundation
import SwiftUI

public enum AlbumCourtyardPlanError: Error, Equatable {
    case emptyAlbumTitle
    case missingItem
    case alreadyDone
}

public struct AlbumCourtyardPlanItem: Codable, Equatable, Identifiable {
    public let id: UUID
    public var title: String
    public var isDone: Bool
    public init(id: UUID = UUID(), title: String, isDone: Bool = false) {
        self.id = id
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.isDone = isDone
    }
}

public struct AlbumCourtyardPlan: Codable, Equatable {
    public static let suggestedTitles = ["분수", "돌바닥 무늬", "창문 반사"]
    public var albumTitle: String
    public private(set) var items: [AlbumCourtyardPlanItem]
    public init(albumTitle: String, items: [AlbumCourtyardPlanItem] = []) {
        self.albumTitle = albumTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        self.items = items.filter { !$0.title.isEmpty }
    }
    public var progressText: String { "\(items.filter { $0.isDone }.count)/\(items.count)" }
    public var isComplete: Bool { !items.isEmpty && items.allSatisfy { $0.isDone } }
    public var remainingTitles: [String] { items.filter { !$0.isDone }.map(\.title) }
    public mutating func add(_ title: String) throws {
        guard !albumTitle.isEmpty else { throw AlbumCourtyardPlanError.emptyAlbumTitle }
        let item = AlbumCourtyardPlanItem(title: title)
        guard !item.title.isEmpty else { throw AlbumCourtyardPlanError.missingItem }
        items.append(item)
    }
    public mutating func addSuggested() throws {
        guard !albumTitle.isEmpty else { throw AlbumCourtyardPlanError.emptyAlbumTitle }
        for title in Self.suggestedTitles where !items.contains(where: { $0.title == title }) {
            items.append(AlbumCourtyardPlanItem(title: title))
        }
    }
    public mutating func complete(id: UUID) throws {
        guard let index = items.firstIndex(where: { $0.id == id }) else { throw AlbumCourtyardPlanError.missingItem }
        guard !items[index].isDone else { throw AlbumCourtyardPlanError.alreadyDone }
        items[index].isDone = true
    }
    public mutating func remove(id: UUID) throws {
        guard let index = items.firstIndex(where: { $0.id == id }) else { throw AlbumCourtyardPlanError.missingItem }
        items.remove(at: index)
    }
    public func encoded() throws -> Data { try JSONEncoder().encode(self) }
    public static func decoded(_ data: Data) throws -> AlbumCourtyardPlan { try JSONDecoder().decode(AlbumCourtyardPlan.self, from: data) }
    public func save(to defaults: UserDefaults, key: String) throws { defaults.set(try encoded(), forKey: key) }
    public static func load(from defaults: UserDefaults, key: String) throws -> AlbumCourtyardPlan? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try decoded(data)
    }
}

public struct AlbumCourtyardPlanView: View {
    @State private var plan: AlbumCourtyardPlan
    @State private var draft = ""
    @State private var errorMessage: String?
    public init(plan: AlbumCourtyardPlan) { _plan = State(initialValue: plan) }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(plan.albumTitle.isEmpty ? "안뜰" : plan.albumTitle).font(.headline)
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
