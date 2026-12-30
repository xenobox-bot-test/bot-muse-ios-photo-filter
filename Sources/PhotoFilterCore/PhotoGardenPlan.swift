import Foundation

public enum PhotoGardenPlanError: Error, Equatable {
    case emptyAlbumTitle
    case missingItem
    case alreadyDone
}

public struct PhotoGardenPlanItem: Codable, Equatable, Identifiable {
    public let id: UUID
    public var title: String
    public var isDone: Bool
    public init(id: UUID = UUID(), title: String, isDone: Bool = false) {
        self.id = id
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.isDone = isDone
    }
}

public struct PhotoGardenPlan: Codable, Equatable {
    public var albumTitle: String
    public private(set) var items: [PhotoGardenPlanItem]
    public init(albumTitle: String, items: [PhotoGardenPlanItem] = []) {
        self.albumTitle = albumTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        self.items = items.filter { !$0.title.isEmpty }
    }
    public var progressText: String { "\(items.filter { $0.isDone }.count)/\(items.count)" }
    public var isComplete: Bool { !items.isEmpty && items.allSatisfy { $0.isDone } }
    public mutating func add(_ title: String) throws {
        guard !albumTitle.isEmpty else { throw PhotoGardenPlanError.emptyAlbumTitle }
        let item = PhotoGardenPlanItem(title: title)
        guard !item.title.isEmpty else { throw PhotoGardenPlanError.missingItem }
        items.append(item)
    }
    public mutating func complete(id: UUID) throws {
        guard let index = items.firstIndex(where: { $0.id == id }) else { throw PhotoGardenPlanError.missingItem }
        guard !items[index].isDone else { throw PhotoGardenPlanError.alreadyDone }
        items[index].isDone = true
    }
    public func encoded() throws -> Data { try JSONEncoder().encode(self) }
    public static func decoded(_ data: Data) throws -> PhotoGardenPlan { try JSONDecoder().decode(PhotoGardenPlan.self, from: data) }
}
