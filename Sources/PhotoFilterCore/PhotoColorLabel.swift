import Foundation
import SwiftUI

public enum PhotoColorLabel: String, Codable, CaseIterable, Identifiable, Sendable {
    case none
    case red
    case orange
    case yellow
    case green
    case blue
    case purple

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .none: return "라벨 없음"
        case .red: return "빨강"
        case .orange: return "주황"
        case .yellow: return "노랑"
        case .green: return "초록"
        case .blue: return "파랑"
        case .purple: return "보라"
        }
    }

    public var color: Color {
        switch self {
        case .none: return .secondary
        case .red: return .red
        case .orange: return .orange
        case .yellow: return .yellow
        case .green: return .green
        case .blue: return .blue
        case .purple: return .purple
        }
    }

    public init(from decoder: Decoder) throws {
        let rawValue = try decoder.singleValueContainer().decode(String.self)
        self = PhotoColorLabel(rawValue: rawValue) ?? .none
    }
}

public struct PhotoLabelAssignment: Codable, Equatable, Identifiable, Sendable {
    public let photoID: UUID
    public var label: PhotoColorLabel

    public var id: UUID { photoID }

    public init(photoID: UUID, label: PhotoColorLabel) {
        self.photoID = photoID
        self.label = label
    }
}

public struct PhotoColorLabelStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [PhotoLabelAssignment] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([PhotoLabelAssignment].self, from: data))
    }

    public func save(_ assignments: [PhotoLabelAssignment]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(assignments)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ assignments: [PhotoLabelAssignment]) -> [PhotoLabelAssignment] {
        var seen: Set<UUID> = []
        return Array(assignments.filter { $0.label != .none && seen.insert($0.photoID).inserted }.prefix(1000))
    }
}

@MainActor
public final class PhotoColorLabelModel: ObservableObject {
    @Published public private(set) var assignments: [PhotoLabelAssignment]
    @Published public private(set) var errorMessage: String?
    private let store: PhotoColorLabelStore
    public let maxAssignmentCount: Int

    public var labeledCount: Int { assignments.count }
    public var summaryText: String { "색상 라벨이 있는 사진 \(labeledCount)개" }

    public init(store: PhotoColorLabelStore, maxAssignmentCount: Int = 1000) {
        self.store = store
        self.maxAssignmentCount = min(1000, max(1, maxAssignmentCount))
        do {
            assignments = Array(try store.load().prefix(self.maxAssignmentCount))
            errorMessage = nil
        } catch {
            assignments = []
            errorMessage = "색상 라벨을 읽을 수 없어요"
        }
    }

    public func label(for photoID: UUID) -> PhotoColorLabel {
        assignments.first { $0.photoID == photoID }?.label ?? .none
    }

    public func count(for label: PhotoColorLabel) -> Int {
        assignments.filter { $0.label == label }.count
    }

    public func photoIDs(with label: PhotoColorLabel) -> [UUID] {
        assignments.filter { $0.label == label }.map(\.photoID)
    }

    public func photos(in library: PhotoLibrary, label: PhotoColorLabel) -> [PhotoItem] {
        if label == .none {
            let labeled = Set(assignments.map(\.photoID))
            return library.photos.filter { !labeled.contains($0.id) }
        }
        let ids = Set(photoIDs(with: label))
        return library.photos.filter { ids.contains($0.id) }
    }

    @discardableResult
    public func setLabel(_ label: PhotoColorLabel, for photoID: UUID) -> Bool {
        if label == .none {
            return removeLabel(for: photoID)
        }
        if let index = assignments.firstIndex(where: { $0.photoID == photoID }) {
            guard assignments[index].label != label else { return false }
            assignments[index].label = label
        } else {
            guard assignments.count < maxAssignmentCount else {
                errorMessage = "색상 라벨은 최대 \(maxAssignmentCount)개까지 저장할 수 있어요"
                return false
            }
            assignments.append(PhotoLabelAssignment(photoID: photoID, label: label))
        }
        return persist()
    }

    @discardableResult
    public func removeLabel(for photoID: UUID) -> Bool {
        let count = assignments.count
        assignments.removeAll { $0.photoID == photoID }
        guard assignments.count < count else { return false }
        return persist()
    }

    @discardableResult
    public func clearLabels(_ label: PhotoColorLabel) -> Int {
        let count = assignments.count
        assignments.removeAll { $0.label == label }
        let removed = count - assignments.count
        guard removed > 0 else { return 0 }
        return persist() ? removed : 0
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            assignments = Array(try store.load().prefix(maxAssignmentCount))
            errorMessage = nil
            return true
        } catch {
            errorMessage = "색상 라벨을 읽을 수 없어요"
            return false
        }
    }

    @discardableResult
    public func clearError() -> Bool {
        guard errorMessage != nil else { return false }
        errorMessage = nil
        return true
    }

    private func persist() -> Bool {
        do {
            try store.save(assignments)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "색상 라벨을 저장할 수 없어요"
            return false
        }
    }
}

public struct PhotoColorLabelPickerView: View {
    @ObservedObject private var model: PhotoColorLabelModel
    private let photo: PhotoItem

    public init(model: PhotoColorLabelModel, photo: PhotoItem) {
        self.model = model
        self.photo = photo
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(photo.title) 색상 라벨")
                .font(.headline)
            HStack(spacing: 10) {
                ForEach(PhotoColorLabel.allCases) { label in
                    Button {
                        model.setLabel(label, for: photo.id)
                    } label: {
                        VStack(spacing: 4) {
                            Circle()
                                .fill(label.color)
                                .frame(width: 24, height: 24)
                                .overlay {
                                    if model.label(for: photo.id) == label {
                                        Circle().stroke(Color.primary, lineWidth: 2)
                                    }
                                }
                            Text(label.displayName)
                                .font(.caption2)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(photo.title) \(label.displayName) 라벨")
                    .accessibilityValue(model.label(for: photo.id) == label ? "지금 선택돼 있어요" : "선택되지 않았어요")
                }
            }
            Text(model.summaryText)
                .font(.caption)
                .foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
        }
    }
}

public struct PhotoColorLabelFilterView: View {
    @ObservedObject private var model: PhotoColorLabelModel
    private let library: PhotoLibrary
    @State private var selectedLabel: PhotoColorLabel = .red

    public init(model: PhotoColorLabelModel, library: PhotoLibrary) {
        self.model = model
        self.library = library
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("색상 라벨", selection: $selectedLabel) {
                ForEach(PhotoColorLabel.allCases) { label in
                    Text("\(label.displayName) \(label == .none ? model.photos(in: library, label: .none).count : model.count(for: label))개").tag(label)
                }
            }
            let photos = model.photos(in: library, label: selectedLabel)
            if photos.isEmpty {
                Text("\(selectedLabel.displayName) 라벨 사진이 없어요")
                    .foregroundStyle(.secondary)
            } else {
                List(photos) { photo in
                    HStack {
                        Circle()
                            .fill(selectedLabel.color)
                            .frame(width: 12, height: 12)
                        VStack(alignment: .leading) {
                            Text(photo.title)
                            Text(photo.album)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(photo.title), \(selectedLabel.displayName) 라벨, 앨범 \(photo.album)")
                }
            }
            if selectedLabel != .none, model.count(for: selectedLabel) > 0 {
                Button("\(selectedLabel.displayName) 라벨 모두 지우기") {
                    model.clearLabels(selectedLabel)
                }
            }
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
        }
    }
}
