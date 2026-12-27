import Foundation
import SwiftUI

public enum PhotoTopPicks {
    public static let defaultLimit = 10
    public static let defaultMinimumRating = 4

    public static func picks(from library: PhotoLibrary, limit: Int = defaultLimit, minimumRating: Int = defaultMinimumRating) -> [PhotoItem] {
        let boundedLimit = min(50, max(0, limit))
        let threshold = PhotoItem.normalizedRating(minimumRating)
        guard boundedLimit > 0 else { return [] }
        return library.photos
            .filter { !$0.isArchived && ($0.isPinned || $0.rating >= threshold) }
            .sorted { lhs, rhs in
                if lhs.isPinned != rhs.isPinned { return lhs.isPinned }
                if lhs.rating != rhs.rating { return lhs.rating > rhs.rating }
                let order = lhs.title.localizedCaseInsensitiveCompare(rhs.title)
                if order != .orderedSame { return order == .orderedAscending }
                return lhs.id.uuidString < rhs.id.uuidString
            }
            .prefix(boundedLimit)
            .map { $0 }
    }

    public static func summaryText(for picks: [PhotoItem]) -> String {
        picks.isEmpty ? "베스트 사진이 아직 없어요. 별점 4점 이상을 주거나 사진을 고정해 보세요" : "베스트 사진 \(picks.count)개"
    }

    public static func rowText(for photo: PhotoItem) -> String {
        let stars = photo.rating > 0 ? "별점 \(photo.rating)점" : "별점 없음"
        return photo.isPinned ? "\(photo.title) · \(photo.album) · \(stars) · 고정됨" : "\(photo.title) · \(photo.album) · \(stars)"
    }
}

public struct PhotoTopPicksView: View {
    private let library: PhotoLibrary

    public init(library: PhotoLibrary) {
        self.library = library
    }

    public var body: some View {
        let picks = PhotoTopPicks.picks(from: library)
        VStack(alignment: .leading, spacing: 8) {
            Text("베스트 사진").font(.headline)
            Text(PhotoTopPicks.summaryText(for: picks))
                .font(.caption)
                .foregroundStyle(.secondary)
            ForEach(picks) { photo in
                Text(PhotoTopPicks.rowText(for: photo))
                    .accessibilityLabel(PhotoTopPicks.rowText(for: photo))
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(PhotoTopPicks.summaryText(for: picks))
    }
}
