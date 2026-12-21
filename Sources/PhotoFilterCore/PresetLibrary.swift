import Foundation
import SwiftUI

extension FilterSettings: Codable {
    private enum CodingKeys: String, CodingKey {
        case exposure
        case contrast
        case saturation
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            exposure: try container.decode(Double.self, forKey: .exposure),
            contrast: try container.decode(Double.self, forKey: .contrast),
            saturation: try container.decode(Double.self, forKey: .saturation)
        )
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(exposure, forKey: .exposure)
        try container.encode(contrast, forKey: .contrast)
        try container.encode(saturation, forKey: .saturation)
    }
}

public struct CustomPreset: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var name: String
    public var settings: FilterSettings

    public init(id: UUID = UUID(), name: String, settings: FilterSettings) {
        self.id = id
        self.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.settings = settings
    }
}

public struct PresetStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL) {
        self.fileURL = fileURL
    }

    public func load() throws -> [CustomPreset] {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
        return try JSONDecoder().decode([CustomPreset].self, from: Data(contentsOf: fileURL))
    }

    public func save(_ presets: [CustomPreset]) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(presets).write(to: fileURL, options: .atomic)
    }
}

public struct PhotoItem: Codable, Equatable, Identifiable, Sendable {
    public let id: UUID
    public var title: String
    public var album: String
    public var tags: [String]

    public init(id: UUID = UUID(), title: String, album: String, tags: [String] = []) {
        self.id = id
        self.title = title
        self.album = album
        self.tags = Array(Set(tags.map { $0.lowercased() })).sorted()
    }
}

public struct PhotoLibrary: Equatable, Sendable {
    public var photos: [PhotoItem]

    public init(photos: [PhotoItem] = []) {
        self.photos = photos
    }

    public var albums: [String] {
        Array(Set(photos.map(\.album))).sorted()
    }

    public var tags: [String] {
        Array(Set(photos.flatMap(\.tags))).sorted()
    }

    public func photos(album: String?, tag: String?) -> [PhotoItem] {
        photos.filter { photo in
            (album == nil || photo.album == album) && (tag == nil || photo.tags.contains(tag!.lowercased()))
        }
    }
}

public struct PhotoLibraryView: View {
    public let library: PhotoLibrary
    @State private var selectedAlbum: String?
    @State private var selectedTag: String?

    public init(library: PhotoLibrary) {
        self.library = library
    }

    public var body: some View {
        VStack {
            Picker("앨범", selection: $selectedAlbum) {
                Text("전체").tag(String?.none)
                ForEach(library.albums, id: \.self) { album in
                    Text(album).tag(String?.some(album))
                }
            }
            Picker("태그", selection: $selectedTag) {
                Text("전체").tag(String?.none)
                ForEach(library.tags, id: \.self) { tag in
                    Text(tag).tag(String?.some(tag))
                }
            }
            List(library.photos(album: selectedAlbum, tag: selectedTag)) { photo in
                VStack(alignment: .leading) {
                    Text(photo.title)
                    Text(photo.tags.joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}
