import Foundation
import SwiftUI

public enum WatermarkPosition: String, Codable, CaseIterable, Identifiable, Sendable {
    case topLeading
    case topTrailing
    case bottomLeading
    case bottomTrailing
    case center

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .topLeading: return "왼쪽 위"
        case .topTrailing: return "오른쪽 위"
        case .bottomLeading: return "왼쪽 아래"
        case .bottomTrailing: return "오른쪽 아래"
        case .center: return "가운데"
        }
    }
}

public struct WatermarkProfile: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var name: String
    public var text: String
    public var position: WatermarkPosition
    public var opacity: Double
    public var scale: Double
    public var marginFraction: Double
    public var isEnabled: Bool
    public var isDefault: Bool
    public var createdAt: Date

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case text
        case position
        case opacity
        case scale
        case marginFraction
        case isEnabled
        case isDefault
        case createdAt
    }

    public init(
        id: UUID = UUID(),
        name: String,
        text: String,
        position: WatermarkPosition = .bottomTrailing,
        opacity: Double = 0.85,
        scale: Double = 0.06,
        marginFraction: Double = 0.04,
        isEnabled: Bool = true,
        isDefault: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = Self.normalized(name, limit: 80)
        self.text = Self.normalized(text, limit: 80)
        self.position = position
        self.opacity = Self.clamped(opacity, lower: 0.05, upper: 1, fallback: 0.85)
        self.scale = Self.clamped(scale, lower: 0.02, upper: 0.25, fallback: 0.06)
        self.marginFraction = Self.clamped(marginFraction, lower: 0, upper: 0.2, fallback: 0.04)
        self.isEnabled = isEnabled
        self.isDefault = isDefault
        self.createdAt = createdAt
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            id: try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID(),
            name: try container.decode(String.self, forKey: .name),
            text: try container.decode(String.self, forKey: .text),
            position: try container.decodeIfPresent(WatermarkPosition.self, forKey: .position) ?? .bottomTrailing,
            opacity: try container.decodeIfPresent(Double.self, forKey: .opacity) ?? 0.85,
            scale: try container.decodeIfPresent(Double.self, forKey: .scale) ?? 0.06,
            marginFraction: try container.decodeIfPresent(Double.self, forKey: .marginFraction) ?? 0.04,
            isEnabled: try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true,
            isDefault: try container.decodeIfPresent(Bool.self, forKey: .isDefault) ?? false,
            createdAt: try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date(timeIntervalSince1970: 0)
        )
    }

    public var isValid: Bool { !name.isEmpty && !text.isEmpty }
    public var opacityPercent: Int { Int((opacity * 100).rounded()) }
    public var scalePercent: Int { Int((scale * 100).rounded()) }
    public var summaryText: String {
        "\(name) · \(text) · \(position.displayName) · 투명도 \(opacityPercent)% · 크기 \(scalePercent)%"
    }
    public var previewText: String {
        isEnabled ? text : "워터마크 꺼짐"
    }
    public var accessibilitySummaryText: String {
        AccessibilityText.bounded(
            "\(isDefault ? "기본 " : "")워터마크, \(summaryText), \(isEnabled ? "켜짐" : "꺼짐")"
        )
    }

    public func fontSize(forImageWidth width: Double) -> Double {
        guard width.isFinite, width > 0 else { return 0 }
        return min(max(width * scale, 8), 512)
    }

    public func margin(forImageWidth width: Double) -> Double {
        guard width.isFinite, width > 0 else { return 0 }
        return width * marginFraction
    }

    static func normalized(_ value: String, limit: Int) -> String {
        String(value.trimmingCharacters(in: .whitespacesAndNewlines).prefix(limit))
    }

    static func clamped(_ value: Double, lower: Double, upper: Double, fallback: Double) -> Double {
        guard value.isFinite else { return fallback }
        return min(max(value, lower), upper)
    }
}

public struct WatermarkProfileStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load(maxBytes: Int = BoundedJSONFile.defaultMaxBytes) throws -> [WatermarkProfile] {
        guard let data = try BoundedJSONFile.data(at: fileURL, maxBytes: maxBytes) else { return [] }
        return Self.normalized(try JSONDecoder().decode([WatermarkProfile].self, from: data))
    }

    public func save(_ profiles: [WatermarkProfile]) throws {
        try BoundedJSONFile.validate(fileURL)
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(Self.normalized(profiles)).write(to: fileURL, options: .atomic)
    }

    static func normalized(_ profiles: [WatermarkProfile]) -> [WatermarkProfile] {
        var seenIDs: Set<UUID> = []
        var seenNames: Set<String> = []
        var kept = Array(
            profiles.filter {
                $0.isValid
                    && seenIDs.insert($0.id).inserted
                    && seenNames.insert($0.name.lowercased()).inserted
            }.prefix(30)
        )
        var defaultKept = false
        for index in kept.indices where kept[index].isDefault {
            if defaultKept {
                kept[index].isDefault = false
            } else {
                defaultKept = true
            }
        }
        return kept
    }
}

@MainActor
public final class WatermarkProfileModel: ObservableObject {
    @Published public private(set) var profiles: [WatermarkProfile]
    @Published public private(set) var errorMessage: String?
    private let store: WatermarkProfileStore
    public let maxProfileCount: Int

    public init(store: WatermarkProfileStore, maxProfileCount: Int = 30) {
        self.store = store
        self.maxProfileCount = min(30, max(1, maxProfileCount))
        do {
            profiles = Array(try store.load().prefix(self.maxProfileCount))
            errorMessage = nil
        } catch {
            profiles = []
            errorMessage = "워터마크를 읽을 수 없어요"
        }
    }

    public var sortedProfiles: [WatermarkProfile] {
        profiles.sorted {
            if $0.isDefault != $1.isDefault { return $0.isDefault && !$1.isDefault }
            if $0.isEnabled != $1.isEnabled { return $0.isEnabled && !$1.isEnabled }
            let order = $0.name.localizedCaseInsensitiveCompare($1.name)
            if order != .orderedSame { return order == .orderedAscending }
            return $0.id.uuidString < $1.id.uuidString
        }
    }

    public var defaultProfile: WatermarkProfile? {
        profiles.first(where: \.isDefault) ?? sortedProfiles.first(where: \.isEnabled)
    }

    public var enabledCount: Int { profiles.filter(\.isEnabled).count }
    public var summaryText: String {
        "워터마크 \(profiles.count)개 · 켜짐 \(enabledCount)개\(defaultProfile.map { " · 기본 \($0.name)" } ?? "")"
    }

    @discardableResult
    public func reload() -> Bool {
        do {
            profiles = Array(try store.load().prefix(maxProfileCount))
            errorMessage = nil
            return true
        } catch {
            errorMessage = "워터마크를 읽을 수 없어요"
            return false
        }
    }

    @discardableResult
    public func add(
        name: String,
        text: String,
        position: WatermarkPosition = .bottomTrailing,
        opacity: Double = 0.85,
        scale: Double = 0.06,
        marginFraction: Double = 0.04,
        isEnabled: Bool = true,
        isDefault: Bool = false
    ) -> Bool {
        let profile = WatermarkProfile(
            name: name,
            text: text,
            position: position,
            opacity: opacity,
            scale: scale,
            marginFraction: marginFraction,
            isEnabled: isEnabled,
            isDefault: isDefault || profiles.isEmpty
        )
        guard !profile.name.isEmpty else {
            errorMessage = "워터마크 이름을 입력해 주세요"
            return false
        }
        guard !profile.text.isEmpty else {
            errorMessage = "워터마크 문구를 입력해 주세요"
            return false
        }
        guard profiles.count < maxProfileCount else {
            errorMessage = "워터마크는 최대 \(maxProfileCount)개까지 만들 수 있어요"
            return false
        }
        guard !profiles.contains(where: { $0.name.localizedCaseInsensitiveCompare(profile.name) == .orderedSame }) else {
            errorMessage = "같은 이름의 워터마크가 이미 있어요"
            return false
        }
        var next = profiles
        if profile.isDefault {
            for index in next.indices {
                next[index].isDefault = false
            }
        }
        return persist(next + [profile])
    }

    @discardableResult
    public func update(
        _ id: UUID,
        name: String,
        text: String,
        position: WatermarkPosition,
        opacity: Double,
        scale: Double,
        marginFraction: Double
    ) -> Bool {
        guard let index = profiles.firstIndex(where: { $0.id == id }) else {
            errorMessage = "워터마크를 찾을 수 없어요"
            return false
        }
        var next = profiles
        next[index] = WatermarkProfile(
            id: id,
            name: name,
            text: text,
            position: position,
            opacity: opacity,
            scale: scale,
            marginFraction: marginFraction,
            isEnabled: profiles[index].isEnabled,
            isDefault: profiles[index].isDefault,
            createdAt: profiles[index].createdAt
        )
        guard next[index].isValid else {
            errorMessage = "워터마크 이름과 문구를 확인해 주세요"
            return false
        }
        guard !next.contains(where: { $0.id != id && $0.name.localizedCaseInsensitiveCompare(next[index].name) == .orderedSame }) else {
            errorMessage = "같은 이름의 워터마크가 이미 있어요"
            return false
        }
        return persist(next)
    }

    @discardableResult
    public func toggleEnabled(_ id: UUID) -> Bool {
        guard let index = profiles.firstIndex(where: { $0.id == id }) else {
            errorMessage = "워터마크를 찾을 수 없어요"
            return false
        }
        var next = profiles
        next[index].isEnabled.toggle()
        return persist(next)
    }

    @discardableResult
    public func setDefault(_ id: UUID) -> Bool {
        guard profiles.contains(where: { $0.id == id }) else {
            errorMessage = "워터마크를 찾을 수 없어요"
            return false
        }
        var next = profiles
        for index in next.indices {
            next[index].isDefault = next[index].id == id
            if next[index].id == id {
                next[index].isEnabled = true
            }
        }
        return persist(next)
    }

    @discardableResult
    public func delete(_ id: UUID) -> Bool {
        guard let removed = profiles.first(where: { $0.id == id }) else {
            errorMessage = "지울 워터마크를 찾을 수 없어요"
            return false
        }
        var next = profiles.filter { $0.id != id }
        if removed.isDefault, !next.isEmpty, !next.contains(where: \.isDefault) {
            next[0].isDefault = true
            next[0].isEnabled = true
        }
        return persist(next)
    }

    @discardableResult
    public func clearError() -> Bool {
        guard errorMessage != nil else { return false }
        errorMessage = nil
        return true
    }

    private func persist(_ next: [WatermarkProfile]) -> Bool {
        do {
            try store.save(next)
            profiles = WatermarkProfileStore.normalized(next)
            errorMessage = nil
            return true
        } catch {
            errorMessage = "워터마크를 저장할 수 없어요"
            return false
        }
    }
}

public struct WatermarkProfileView: View {
    @ObservedObject private var model: WatermarkProfileModel
    @State private var name = ""
    @State private var text = ""
    @State private var position: WatermarkPosition = .bottomTrailing
    @State private var opacity = 0.85
    @State private var scale = 0.06
    @State private var isDefault = false

    public init(model: WatermarkProfileModel) {
        self.model = model
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("워터마크").font(.headline)
            TextField("프로필 이름", text: $name)
            TextField("표시 문구", text: $text)
            Picker("위치", selection: $position) {
                ForEach(WatermarkPosition.allCases) { position in
                    Text(position.displayName).tag(position)
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("투명도 \(Int((opacity * 100).rounded()))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Slider(value: $opacity, in: 0.05...1)
                    .accessibilityLabel("워터마크 투명도")
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("크기 \(Int((scale * 100).rounded()))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Slider(value: $scale, in: 0.02...0.25)
                    .accessibilityLabel("워터마크 크기")
            }
            Toggle("기본 워터마크로 쓰기", isOn: $isDefault)
            Button("워터마크 만들기") {
                if model.add(name: name, text: text, position: position, opacity: opacity, scale: scale, isDefault: isDefault) {
                    name = ""
                    text = ""
                    isDefault = false
                }
            }
            Text(model.summaryText)
                .font(.caption)
                .foregroundStyle(.secondary)
            if let errorMessage = model.errorMessage {
                ErrorMessageView(message: errorMessage)
            }
            if model.sortedProfiles.isEmpty {
                Text("아직 워터마크가 없어요")
                    .foregroundStyle(.secondary)
            } else {
                List(model.sortedProfiles) { profile in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(profile.isDefault ? "기본 · \(profile.name)" : profile.name)
                        Text(profile.summaryText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(profile.previewText)
                            .font(.caption)
                            .opacity(profile.isEnabled ? profile.opacity : 0.5)
                        HStack {
                            Button("기본으로") { model.setDefault(profile.id) }
                            Button(profile.isEnabled ? "끄기" : "켜기") { model.toggleEnabled(profile.id) }
                            Button("삭제", role: .destructive) { model.delete(profile.id) }
                        }
                        .font(.caption)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(profile.accessibilitySummaryText)
                }
            }
        }
    }
}
