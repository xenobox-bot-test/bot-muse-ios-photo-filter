import Foundation

public enum AlbumCityPlanError: Error, Equatable {
    case emptyAlbumTitle
    case missingItem
    case alreadyDone
}

public struct AlbumCityPlanItem: Codable, Equatable, Identifiable {
    public let id: UUID
    public var title: String
    public var isDone: Bool
    public init(id: UUID = UUID(), title: String, isDone: Bool = false) {
        self.id = id
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.isDone = isDone
    }
}

public struct AlbumCityPlan: Codable, Equatable {
    public var albumTitle: String
    public private(set) var items: [AlbumCityPlanItem]
    public init(albumTitle: String, items: [AlbumCityPlanItem] = []) {
        self.albumTitle = albumTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        self.items = items.filter { !$0.title.isEmpty }
    }
    public var progressText: String { "\(items.filter { $0.isDone }.count)/\(items.count)" }
    public var isComplete: Bool { !items.isEmpty && items.allSatisfy { $0.isDone } }
    public mutating func add(_ title: String) throws {
        guard !albumTitle.isEmpty else { throw AlbumCityPlanError.emptyAlbumTitle }
        let item = AlbumCityPlanItem(title: title)
        guard !item.title.isEmpty else { throw AlbumCityPlanError.missingItem }
        items.append(item)
    }
    public mutating func complete(id: UUID) throws {
        guard let index = items.firstIndex(where: { $0.id == id }) else { throw AlbumCityPlanError.missingItem }
        guard !items[index].isDone else { throw AlbumCityPlanError.alreadyDone }
        items[index].isDone = true
    }
    public func encoded() throws -> Data { try JSONEncoder().encode(self) }
    public static func decoded(_ data: Data) throws -> AlbumCityPlan { try JSONDecoder().decode(AlbumCityPlan.self, from: data) }
}
