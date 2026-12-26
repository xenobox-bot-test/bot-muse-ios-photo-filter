import Foundation
import SwiftUI

public struct PhotoCaption: Codable, Equatable, Identifiable, Sendable {
    public let photoID: UUID
    public var text: String {
        didSet { text = Self.normalizedText(text) }
    }
    public var updatedAt: Date

    public var id: UUID { photoID }

    public init(photoID: UUID, text: String, updatedAt: Date = Date()) {
        self.photoID = photoID
        self.text = Self.normalizedText(text)
        self.updatedAt = updatedAt
    }

    private enum CodingKeys: String, CodingKey {
        case photoID
        case text
        case updatedAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            photoID: try container.decode(UUID.self, forKey: .photoID),
            text: try container.decode(String.self, forKey: .text),
            updatedAt: try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? Date(timeIntervalSince1970: 0)
        )
    }

    public var hashtags: [String] {
        var seen: Set<String> = []
        return text.split(whereSeparator: { $0.isWhitespace }).compactMap { token -> String? in
            guard token.hasPrefix("#"), token.count > 1 else { return nil }
            let tag = String(token.dropFirst().prefix(40)).lowercased()
            guard !tag.isEmpty, seen.insert(tag).inserted else { return nil }
            return tag
        }
    }

    public var characterCountText: String { "설명 \(text.count)자" }
    public var accessibilitySummaryText: String {
        AccessibilityText.bounded(text.isEmpty ? "사진 설명 없음" : "사진 설명, \(text)")
    }

    public static func normalizedText(_ value: String) -> String {
        String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(280))
    }
}

public struct PhotoCaptionStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [PhotoCaption] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([PhotoCaption].self, from: data))
    }

    public func save(_ captions: [PhotoCaption]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(captions)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ captions: [PhotoCaption]) -> [PhotoCaption] {
        var seen: Set<UUID> = []
        return Array(captions.filter { !$0.text.isEmpty && seen.insert($0.photoID).inserted }.prefix(1000))
    }
}

@MainActor
public final class PhotoCaptionModel: ObservableObject {
    @Published public private(set) var captions: [PhotoCaption]
    @Published public private(set) var errorMessage: String?
    private let store: PhotoCaptionStore
    public let maxCaptionCount: Int

    public var captionCount: Int { captions.count }
    public var summaryText: String { "설명이 있는 사진 \(captionCount)개" }

    public init(store: PhotoCaptionStore, maxCaptionCount: Int = 1000) {
        self.store = store
        self.maxCaptionCount = min(1000, max(1, maxCaptionCount))
        do {
            captions = Array(try store.load().prefix(self.maxCaptionCount))
            errorMessage = nil
        } catch {
            captions = []
            errorMessage = "사진 설명을 읽을 수 없어요"
        }
    }

    public func caption(for photoID: UUID) -> PhotoCaption? {
        captions.first { $0.photoID == photoID }
    }

    public func text(for photoID: UUID) -> String {
        caption(for: photoID)?.text ?? ""
    }

    @discardableResult
    public func setCaption(_ text: String, for photoID: UUID, now: Date = Date()) -> Bool {
        let clean = PhotoCaption.normalizedText(text)
        if clean.isEmpty {
            return removeCaption(for: photoID)
        }
        if let index = captions.firstIndex(where: { $0.photoID == photoID }) {
            guard captions[index].text != clean else { return false }
            captions[index].text = clean
            captions[index].updatedAt = now
        } else {
            guard captions.count < maxCaptionCount else {
                errorMessage = "사진 설명은 최대 \(maxCaptionCount)개까지 저장할 수 있어요"
                return false
            }
            captions.append(PhotoCaption(photoID: photoID, text: clean, updatedAt: now))
        }
        return persist()
    }

    @discardableResult
    public func removeCaption(for photoID: UUID) -> Bool {
        let count = captions.count
        captions.removeAll { $0.photoID == photoID }
        guard captions.count < count else { return false }
        return persist()
    }

    public func search(_ query: String) -> [PhotoCaption] {
        let clean = String(query.trimmingCharacters(in: .whitespacesAndNewlines).trimmingCharacters(in: CharacterSet(charactersIn: "#")).prefix(120))
        guard !clean.isEmpty else { return captions }
        return captions.filter {
            $0.text.localizedCaseInsensitiveContains(clean)
                || $0.hashtags.contains { $0.localizedCaseInsensitiveContains(clean) }
        }
    }

    public var allHashtags: [String] {
        Array(Set(captions.flatMap(\.hashtags))).sorted()
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            captions = Array(try store.load().prefix(maxCaptionCount))
            errorMessage = nil
            return true
        } catch {
            errorMessage = "사진 설명을 읽을 수 없어요"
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
            try store.save(captions)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "사진 설명을 저장할 수 없어요"
            return false
        }
    }
}

public struct PhotoCaptionEditorView: View {
    @ObservedObject private var model: PhotoCaptionModel
    private let photo: PhotoItem
    @State private var draft: String

    public init(model: PhotoCaptionModel, photo: PhotoItem) {
        self.model = model
        self.photo = photo
        _draft = State(initialValue: model.text(for: photo.id))
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("\(photo.title) 설명")
                .font(.headline)
            TextField("사진 설명, #해시태그", text: $draft, axis: .vertical)
                .lineLimit(3...6)
                .accessibilityLabel("\(photo.title) 사진 설명")
            Text("설명 \(PhotoCaption.normalizedText(draft).count)자 / 최대 280자")
                .font(.caption)
                .foregroundStyle(.secondary)
            HStack {
                Button("설명 저장") {
                    if model.setCaption(draft, for: photo.id) {
                        draft = model.text(for: photo.id)
                    }
                }
                .accessibilityHint("설명을 저장해요. 비워 두면 설명이 지워져요")
                if model.caption(for: photo.id) != nil {
                    Button("설명 지우기") {
                        if model.removeCaption(for: photo.id) {
                            draft = ""
                        }
                    }
                }
            }
            if let caption = model.caption(for: photo.id), !caption.hashtags.isEmpty {
                Text(caption.hashtags.map { "#\($0)" }.joined(separator: " "))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("해시태그 \(caption.hashtags.joined(separator: ", "))")
            }
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            Text(model.summaryText)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
