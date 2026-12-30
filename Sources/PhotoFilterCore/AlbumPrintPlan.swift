import Foundation
import SwiftUI

public enum PrintPaperSize: String, Codable, CaseIterable, Sendable {
    case fourBySix
    case fiveBySeven
    case eightByTen
    case a4

    public var title: String {
        switch self {
        case .fourBySix: return "4×6"
        case .fiveBySeven: return "5×7"
        case .eightByTen: return "8×10"
        case .a4: return "A4"
        }
    }
}

public struct AlbumPrintPlan: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var name: String
    public var album: String
    public var paperSize: PrintPaperSize
    public var copiesPerPhoto: Int
    public var unitPriceWon: Int
    public var includesArchived: Bool
    public var createdAt: Date

    public init(id: UUID = UUID(), name: String, album: String, paperSize: PrintPaperSize = .fourBySix, copiesPerPhoto: Int = 1, unitPriceWon: Int = 0, includesArchived: Bool = false, createdAt: Date = Date()) {
        self.id = id
        self.name = String(name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(60))
        self.album = String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.paperSize = paperSize
        self.copiesPerPhoto = min(20, max(1, copiesPerPhoto))
        self.unitPriceWon = min(100000, max(0, unitPriceWon))
        self.includesArchived = includesArchived
        self.createdAt = createdAt
    }

    public var isValid: Bool { !name.isEmpty && !album.isEmpty }

    public func photos(in library: PhotoLibrary) -> [PhotoItem] {
        library.photos(album: album, tag: nil, includeArchived: includesArchived)
    }

    public func printCount(in library: PhotoLibrary) -> Int {
        photos(in: library).count * copiesPerPhoto
    }

    public func estimatedCostWon(in library: PhotoLibrary) -> Int {
        printCount(in: library) * unitPriceWon
    }

    public func summaryText(in library: PhotoLibrary) -> String {
        "\(name) · \(album) · \(paperSize.title) · \(printCount(in: library))장 · 예상 \(estimatedCostWon(in: library))원"
    }
}

public struct AlbumPrintPlanStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }

    public func load() throws -> [AlbumPrintPlan] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([AlbumPrintPlan].self, from: data))
    }

    public func save(_ plans: [AlbumPrintPlan]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(plans)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ plans: [AlbumPrintPlan]) -> [AlbumPrintPlan] {
        var seen: Set<UUID> = []
        let clean = plans.map { AlbumPrintPlan(id: $0.id, name: $0.name, album: $0.album, paperSize: $0.paperSize, copiesPerPhoto: $0.copiesPerPhoto, unitPriceWon: $0.unitPriceWon, includesArchived: $0.includesArchived, createdAt: $0.createdAt) }
        return Array(clean.filter { $0.isValid && seen.insert($0.id).inserted }.prefix(100))
    }
}

@MainActor
public final class AlbumPrintPlanModel: ObservableObject {
    @Published public private(set) var plans: [AlbumPrintPlan]
    @Published public private(set) var errorMessage: String?
    private let store: AlbumPrintPlanStore

    public init(store: AlbumPrintPlanStore) {
        self.store = store
        do {
            plans = try store.load()
            errorMessage = nil
        } catch {
            plans = []
            errorMessage = "인쇄 계획을 읽을 수 없어요"
        }
    }

    public var summaryText: String { "인쇄 계획 \(plans.count)개" }

    @discardableResult
    public func add(name: String, album: String, paperSize: PrintPaperSize, copiesPerPhoto: Int, unitPriceWon: Int, includesArchived: Bool = false) -> Bool {
        let plan = AlbumPrintPlan(name: name, album: album, paperSize: paperSize, copiesPerPhoto: copiesPerPhoto, unitPriceWon: unitPriceWon, includesArchived: includesArchived)
        guard plan.isValid else {
            errorMessage = "계획 이름과 앨범을 입력해 주세요"
            return false
        }
        guard plans.count < 100 else {
            errorMessage = "인쇄 계획은 최대 100개까지 만들 수 있어요"
            return false
        }
        guard !plans.contains(where: { $0.name.localizedCaseInsensitiveCompare(plan.name) == .orderedSame }) else {
            errorMessage = "같은 이름의 인쇄 계획이 이미 있어요"
            return false
        }
        return persist(plans + [plan])
    }

    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = plans.filter { $0.id != id }
        guard next.count < plans.count else {
            errorMessage = "지울 인쇄 계획을 찾을 수 없어요"
            return false
        }
        return persist(next)
    }

    private func persist(_ next: [AlbumPrintPlan]) -> Bool {
        do {
            try store.save(next)
            plans = AlbumPrintPlanStore.normalized(next)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "인쇄 계획을 저장할 수 없어요"
            return false
        }
    }
}

public struct AlbumPrintPlanView: View {
    @ObservedObject private var model: AlbumPrintPlanModel
    public let library: PhotoLibrary
    @State private var name = ""
    @State private var album = ""
    @State private var paperSize = PrintPaperSize.fourBySix
    @State private var copies = 1
    @State private var unitPrice = 0

    public init(model: AlbumPrintPlanModel, library: PhotoLibrary) {
        self.model = model
        self.library = library
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("앨범 인쇄 계획").font(.headline)
            TextField("계획 이름", text: $name)
            Picker("앨범", selection: $album) {
                Text("앨범을 골라 주세요").tag("")
                ForEach(library.albums, id: \.self) { Text($0).tag($0) }
            }
            Picker("인화 크기", selection: $paperSize) {
                ForEach(PrintPaperSize.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            Stepper("사진마다 \(copies)장", value: $copies, in: 1...20)
            Stepper("장당 \(unitPrice)원", value: $unitPrice, in: 0...100000, step: 100)
            Button("인쇄 계획 저장하기") {
                if model.add(name: name, album: album, paperSize: paperSize, copiesPerPhoto: copies, unitPriceWon: unitPrice) {
                    name = ""
                }
            }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.plans.isEmpty {
                Text("아직 인쇄 계획이 없어요").foregroundStyle(.secondary)
            } else {
                List(model.plans) { plan in
                    HStack {
                        Text(plan.summaryText(in: library))
                        Spacer()
                        Button("삭제", role: .destructive) { model.delete(plan.id) }
                    }
                    .accessibilityLabel(AccessibilityText.bounded(plan.summaryText(in: library)))
                }
            }
        }
    }
}
