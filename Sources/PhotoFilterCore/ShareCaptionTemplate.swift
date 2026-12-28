import Foundation
import SwiftUI

public struct ShareCaptionTemplate: Codable, Equatable, Identifiable, Sendable {
    public static let supportedPlaceholders = ["title", "album", "tags", "hashtags", "rating"]
    public let id: UUID
    public var name: String
    public var body: String
    public var isPinned: Bool
    public var createdAt: Date

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case body
        case isPinned
        case createdAt
    }

    public init(
        id: UUID = UUID(),
        name: String,
        body: String,
        isPinned: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = Self.normalized(name, limit: 80)
        self.body = Self.normalized(body, limit: 500)
        self.isPinned = isPinned
        self.createdAt = createdAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID(),
            name: try container.decode(String.self, forKey: .name),
            body: try container.decode(String.self, forKey: .body),
            isPinned: try container.decodeIfPresent(Bool.self, forKey: .isPinned) ?? false,
            createdAt: try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date(timeIntervalSince1970: 0)
        )
    }

    public var placeholders: [String] {
        Self.placeholders(in: body)
    }

    public var unknownPlaceholders: [String] {
        placeholders.filter { !Self.supportedPlaceholders.contains($0) }
    }

    public var isValid: Bool {
        !name.isEmpty && !body.isEmpty && unknownPlaceholders.isEmpty
    }

    public var summaryText: String {
        placeholders.isEmpty ? name : "\(name) · \(placeholders.map { "{\($0)}" }.joined(separator: " "))"
    }

    public var accessibilitySummaryText: String {
        AccessibilityText.bounded(isPinned ? "고정된 캡션 템플릿, \(summaryText)" : "캡션 템플릿, \(summaryText)")
    }

    public func render(for photo: PhotoItem) -> String {
        var result = body
        let tags = photo.tags.joined(separator: ", ")
        let hashtags = photo.tags.map { "#\($0)" }.joined(separator: " ")
        let rating = photo.rating > 0 ? "\(photo.rating)점" : "별점 없음"
        result = result.replacingOccurrences(of: "{title}", with: photo.title)
        result = result.replacingOccurrences(of: "{album}", with: photo.album)
        result = result.replacingOccurrences(of: "{hashtags}", with: hashtags)
        result = result.replacingOccurrences(of: "{tags}", with: tags)
        result = result.replacingOccurrences(of: "{rating}", with: rating)
        return Self.cleanedRender(result)
    }

    public func previewText(for photo: PhotoItem?) -> String {
        render(for: photo ?? PhotoItem(title: "제주 바다", album: "여행", tags: ["바다", "여름"], rating: 5))
    }

    static func placeholders(in body: String) -> [String] {
        var found: [String] = []
        var current: String?
        for character in body {
            if character == "{" {
                current = ""
            } else if character == "}", let value = current {
                let clean = value.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                if !clean.isEmpty, clean.count <= 24, !found.contains(clean) {
                    found.append(clean)
                }
                current = nil
            } else if current != nil {
                current?.append(character)
                if (current?.count ?? 0) > 32 {
                    current = nil
                }
            }
        }
        return found
    }

    static func cleanedRender(_ value: String) -> String {
        let lines = value
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        return String(lines.joined(separator: "\n").prefix(1000))
    }

    static func normalized(_ value: String, limit: Int) -> String {
        String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
    }
}

public struct ShareCaptionTemplateStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [ShareCaptionTemplate] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([ShareCaptionTemplate].self, from: data))
    }

    public func save(_ templates: [ShareCaptionTemplate]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(templates)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ templates: [ShareCaptionTemplate]) -> [ShareCaptionTemplate] {
        var seenIDs: Set<UUID> = []
        var seenNames: Set<String> = []
        return Array(
            templates.filter {
                $0.isValid
                    && seenIDs.insert($0.id).inserted
                    && seenNames.insert($0.name.lowercased()).inserted
            }.prefix(50)
        )
    }
}

@MainActor
public final class ShareCaptionTemplateModel: ObservableObject {
    @Published public private(set) var templates: [ShareCaptionTemplate]
    @Published public private(set) var errorMessage: String?
    private let store: ShareCaptionTemplateStore
    public let maxTemplateCount: Int

    public init(store: ShareCaptionTemplateStore, maxTemplateCount: Int = 50) {
        self.store = store
        self.maxTemplateCount = min(50, max(1, maxTemplateCount))
        do {
            templates = Array(try store.load().prefix(self.maxTemplateCount))
            errorMessage = nil
        } catch {
            templates = []
            errorMessage = "캡션 템플릿을 읽을 수 없어요"
        }
    }

    public var sortedTemplates: [ShareCaptionTemplate] {
        templates.sorted {
            if $0.isPinned != $1.isPinned { return $0.isPinned && !$1.isPinned }
            let order = $0.name.localizedCaseInsensitiveCompare($1.name)
            if order != .orderedSame { return order == .orderedAscending }
            return $0.id.uuidString < $1.id.uuidString
        }
    }

    public var pinnedCount: Int { templates.filter(\.isPinned).count }
    public var summaryText: String {
        "캡션 템플릿 \(templates.count)개 · 고정 \(pinnedCount)개"
    }
    public var placeholderHintText: String {
        ShareCaptionTemplate.supportedPlaceholders.map { "{\($0)}" }.joined(separator: " ")
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            templates = Array(try store.load().prefix(maxTemplateCount))
            errorMessage = nil
            return true
        } catch {
            errorMessage = "캡션 템플릿을 읽을 수 없어요"
            return false
        }
    }

    @discardableResult
    public func add(name: String, body: String, isPinned: Bool = false) -> Bool {
        let template = ShareCaptionTemplate(name: name, body: body, isPinned: isPinned)
        guard !template.name.isEmpty else {
            errorMessage = "템플릿 이름을 입력해 주세요"
            return false
        }
        guard !template.body.isEmpty else {
            errorMessage = "캡션 내용을 입력해 주세요"
            return false
        }
        guard template.unknownPlaceholders.isEmpty else {
            errorMessage = "지원하지 않는 자리표시자예요: \(template.unknownPlaceholders.map { "{\($0)}" }.joined(separator: " "))"
            return false
        }
        guard templates.count < maxTemplateCount else {
            errorMessage = "캡션 템플릿은 최대 \(maxTemplateCount)개까지 만들 수 있어요"
            return false
        }
        guard !templates.contains(where: { $0.name.localizedCaseInsensitiveCompare(template.name) == .orderedSame }) else {
            errorMessage = "같은 이름의 캡션 템플릿이 이미 있어요"
            return false
        }
        return persist(templates + [template])
    }

    @discardableResult
    public func update(_ id: UUID, name: String, body: String) -> Bool {
        guard let index = templates.firstIndex(where: { $0.id == id }) else {
            errorMessage = "캡션 템플릿을 찾을 수 없어요"
            return false
        }
        var next = templates
        next[index] = ShareCaptionTemplate(
            id: id,
            name: name,
            body: body,
            isPinned: templates[index].isPinned,
            createdAt: templates[index].createdAt
        )
        guard !next[index].name.isEmpty, !next[index].body.isEmpty else {
            errorMessage = "템플릿 이름과 캡션 내용을 확인해 주세요"
            return false
        }
        guard next[index].unknownPlaceholders.isEmpty else {
            errorMessage = "지원하지 않는 자리표시자예요: \(next[index].unknownPlaceholders.map { "{\($0)}" }.joined(separator: " "))"
            return false
        }
        guard !next.contains(where: { $0.id != id && $0.name.localizedCaseInsensitiveCompare(next[index].name) == .orderedSame }) else {
            errorMessage = "같은 이름의 캡션 템플릿이 이미 있어요"
            return false
        }
        return persist(next)
    }

    public func render(templateID: UUID, for photo: PhotoItem) -> String? {
        guard let template = templates.first(where: { $0.id == templateID }) else {
            errorMessage = "캡션 템플릿을 찾을 수 없어요"
            return nil
        }
        errorMessage = nil
        return template.render(for: photo)
    }

    @discardableResult
    public func togglePinned(_ id: UUID) -> Bool {
        guard let index = templates.firstIndex(where: { $0.id == id }) else {
            errorMessage = "캡션 템플릿을 찾을 수 없어요"
            return false
        }
        var next = templates
        next[index].isPinned.toggle()
        return persist(next)
    }

    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        let next = templates.filter { $0.id != id }
        guard next.count < templates.count else {
            errorMessage = "지울 캡션 템플릿을 찾을 수 없어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func clearError() -> Bool {
        guard errorMessage != nil else { return false }
        errorMessage = nil
        return true
    }

    private func persist(_ next: [ShareCaptionTemplate]) -> Bool {
        do {
            try store.save(next)
            templates = ShareCaptionTemplateStore.normalized(next)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "캡션 템플릿을 저장할 수 없어요"
            return false
        }
    }
}

public struct ShareCaptionTemplateView: View {
    @ObservedObject private var model: ShareCaptionTemplateModel
    public let library: PhotoLibrary
    @State private var name = ""
    @State private var bodyText = "{title}\n{hashtags}"
    @State private var isPinned = false

    public init(model: ShareCaptionTemplateModel, library: PhotoLibrary) {
        self.model = model
        self.library = library
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("공유 캡션").font(.headline)
            TextField("템플릿 이름", text: $name)
            TextField("캡션 내용", text: $bodyText, axis: .vertical)
                .lineLimit(3...6)
            Text(model.placeholderHintText)
                .font(.caption)
                .foregroundStyle(.secondary)
            Toggle("맨 위에 고정", isOn: $isPinned)
            Button("캡션 템플릿 만들기") {
                if model.add(name: name, body: bodyText, isPinned: isPinned) {
                    name = ""
                    bodyText = "{title}\n{hashtags}"
                    isPinned = false
                }
            }
            Text(model.summaryText)
                .font(.caption)
                .foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            if model.sortedTemplates.isEmpty {
                Text("아직 캡션 템플릿이 없어요")
                    .foregroundStyle(.secondary)
            } else {
                List(model.sortedTemplates) { template in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(template.isPinned ? "고정 · \(template.name)" : template.name)
                        Text(template.previewText(for: library.photos.first))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        HStack {
                            Button(template.isPinned ? "고정 해제" : "고정") {
                                model.togglePinned(template.id)
                            }
                            Button("삭제", role: .destructive) {
                                model.delete(template.id)
                            }
                        }
                        .font(.caption)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(template.accessibilitySummaryText)
                }
            }
        }
    }
}
