import Foundation
import SwiftUI

public enum PhotoBackupDestination: String, Codable, CaseIterable, Sendable {
    case cloud
    case externalDrive
    case computer

    public var title: String {
        switch self {
        case .cloud: return "클라우드"
        case .externalDrive: return "외장 드라이브"
        case .computer: return "컴퓨터"
        }
    }
}

public enum PhotoBackupFrequency: String, Codable, CaseIterable, Sendable {
    case weekly
    case monthly

    public var title: String {
        switch self {
        case .weekly: return "매주"
        case .monthly: return "매달"
        }
    }

    public var interval: TimeInterval {
        switch self {
        case .weekly: return 604800
        case .monthly: return 2592000
        }
    }
}

public struct PhotoBackupPlan: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var album: String
    public var destination: PhotoBackupDestination
    public var frequency: PhotoBackupFrequency
    public var includeArchived: Bool
    public var lastBackupAt: Date?
    public var createdAt: Date

    public init(id: UUID = UUID(), album: String, destination: PhotoBackupDestination, frequency: PhotoBackupFrequency, includeArchived: Bool = false, lastBackupAt: Date? = nil, createdAt: Date = Date()) {
        self.id = id
        self.album = String(album.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80))
        self.destination = destination
        self.frequency = frequency
        self.includeArchived = includeArchived
        self.lastBackupAt = lastBackupAt
        self.createdAt = createdAt
    }

    public var isValid: Bool { !album.isEmpty }
    public var nextDueAt: Date { (lastBackupAt ?? createdAt).addingTimeInterval(frequency.interval) }
    public func isDue(at date: Date = Date()) -> Bool { nextDueAt <= date }
    public func photoCount(in library: PhotoLibrary) -> Int {
        library.photos(album: album, tag: nil, includeArchived: includeArchived).count
    }
    public func summaryText(in library: PhotoLibrary, at date: Date = Date()) -> String {
        "\(album) · \(photoCount(in: library))장 · \(destination.title) · \(frequency.title)\(isDue(at: date) ? " · 백업할 때예요" : "")"
    }
}

public struct PhotoBackupPlanStore: Sendable {
    public let fileURL: URL
    public init(fileURL: URL) { self.fileURL = fileURL }
    public func load() throws -> [PhotoBackupPlan] {
        guard let data = try BoundedJSONFile.data(at: fileURL) else { return [] }
        return Self.normalized(try JSONDecoder().decode([PhotoBackupPlan].self, from: data))
    }
    public func save(_ plans: [PhotoBackupPlan]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(plans)).write(to: fileURL, options: .atomic)
    }
    static func normalized(_ plans: [PhotoBackupPlan]) -> [PhotoBackupPlan] {
        var seenIDs: Set<UUID> = []
        var seenKeys: Set<String> = []
        let clean = plans.map { PhotoBackupPlan(id: $0.id, album: $0.album, destination: $0.destination, frequency: $0.frequency, includeArchived: $0.includeArchived, lastBackupAt: $0.lastBackupAt, createdAt: $0.createdAt) }
        return Array(clean.filter { plan in
            plan.isValid && seenIDs.insert(plan.id).inserted && seenKeys.insert("\(plan.album.lowercased())|\(plan.destination.rawValue)").inserted
        }.prefix(100))
    }
}

@MainActor
public final class PhotoBackupPlanModel: ObservableObject {
    @Published public private(set) var plans: [PhotoBackupPlan]
    @Published public private(set) var errorMessage: String?
    private let store: PhotoBackupPlanStore
    public init(store: PhotoBackupPlanStore) {
        self.store = store
        do { plans = try store.load(); errorMessage = nil }
        catch { plans = []; errorMessage = "백업 계획을 읽을 수 없어요" }
    }
    public func dueCount(at date: Date = Date()) -> Int { plans.filter { $0.isDue(at: date) }.count }
    public var summaryText: String { "백업 계획 \(plans.count)개 · 지금 할 백업 \(dueCount())개" }
    public func sortedPlans(at date: Date = Date()) -> [PhotoBackupPlan] {
        plans.sorted {
            if $0.isDue(at: date) != $1.isDue(at: date) { return $0.isDue(at: date) }
            if $0.nextDueAt != $1.nextDueAt { return $0.nextDueAt < $1.nextDueAt }
            return $0.id.uuidString < $1.id.uuidString
        }
    }

    @discardableResult
    public func add(album: String, destination: PhotoBackupDestination, frequency: PhotoBackupFrequency, includeArchived: Bool) -> Bool {
        let plan = PhotoBackupPlan(album: album, destination: destination, frequency: frequency, includeArchived: includeArchived)
        guard plan.isValid else { errorMessage = "앨범을 입력해 주세요"; return false }
        guard plans.count < 100 else { errorMessage = "백업 계획은 최대 100개까지 만들 수 있어요"; return false }
        guard !plans.contains(where: { $0.album.localizedCaseInsensitiveCompare(plan.album) == .orderedSame && $0.destination == plan.destination }) else {
            errorMessage = "같은 앨범과 저장 위치의 계획이 이미 있어요"; return false
        }
        return persist(plans + [plan])
    }

    @discardableResult
    public func markBackedUp(_ id: UUID, at date: Date = Date()) -> Bool {
        guard let index = plans.firstIndex(where: { $0.id == id }) else { errorMessage = "백업 계획을 찾을 수 없어요"; return false }
        var next = plans
        next[index].lastBackupAt = date
        return persist(next)
    }

    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = plans.filter { $0.id != id }
        guard next.count < plans.count else { errorMessage = "지울 백업 계획을 찾을 수 없어요"; return false }
        return persist(next)
    }

    private func persist(_ next: [PhotoBackupPlan]) -> Bool {
        do { try store.save(next); plans = PhotoBackupPlanStore.normalized(next); errorMessage = nil; return true }
        catch { errorMessage = "백업 계획을 저장할 수 없어요"; return false }
    }
}

public struct PhotoBackupPlanView: View {
    @ObservedObject private var model: PhotoBackupPlanModel
    public let library: PhotoLibrary
    @State private var album = ""
    @State private var destination = PhotoBackupDestination.cloud
    @State private var frequency = PhotoBackupFrequency.weekly
    @State private var includeArchived = false
    public init(model: PhotoBackupPlanModel, library: PhotoLibrary) { self.model = model; self.library = library }
    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("사진 백업 계획").font(.headline)
            Picker("앨범", selection: $album) {
                Text("앨범을 골라 주세요").tag("")
                ForEach(library.albums, id: \.self) { Text($0).tag($0) }
            }
            Picker("저장 위치", selection: $destination) {
                ForEach(PhotoBackupDestination.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            Picker("주기", selection: $frequency) {
                ForEach(PhotoBackupFrequency.allCases, id: \.self) { Text($0.title).tag($0) }
            }
            Toggle("보관한 사진도 포함", isOn: $includeArchived)
            Button("백업 계획 저장하기") {
                model.add(album: album, destination: destination, frequency: frequency, includeArchived: includeArchived)
            }
            Text(model.summaryText).font(.caption).foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage { ErrorMessageView(message: errorMessage) }
            if model.plans.isEmpty {
                Text("아직 백업 계획이 없어요").foregroundStyle(.secondary)
            } else {
                List(model.sortedPlans()) { plan in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(plan.summaryText(in: library))
                        Text("다음 백업 \(plan.nextDueAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Button("백업했어요") { model.markBackedUp(plan.id) }
                            Button("삭제", role: .destructive) { model.delete(plan.id) }
                        }.font(.caption)
                    }
                    .accessibilityLabel(AccessibilityText.bounded(plan.summaryText(in: library)))
                }
            }
        }
    }
}
