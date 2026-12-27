import Foundation

public struct PhotoDuplicateGroup: Equatable, Identifiable, Sendable {
    public let album: String
    public let baseTitle: String
    public let photos: [PhotoItem]

    public var id: String { "\(album)\u{1F}\(baseTitle)" }
    public var count: Int { photos.count }
    public var extraCount: Int { max(0, photos.count - 1) }
    public var summaryText: String { "\(baseTitle) · \(album) 앨범에 \(count)개" }
    public var accessibilitySummaryText: String {
        AccessibilityText.bounded("중복 후보 \(summaryText), 정리하면 \(extraCount)개를 줄일 수 있어요")
    }
}

extension PhotoLibrary {
    public func duplicateCandidateGroups(includeArchived: Bool = false) -> [PhotoDuplicateGroup] {
        let visible = includeArchived ? photos : photos.filter { !$0.isArchived }
        let grouped = Dictionary(grouping: visible) { photo in
            "\(photo.album.lowercased())\u{1F}\(Self.duplicateBaseTitle(photo.title))"
        }
        return grouped.values
            .filter { $0.count > 1 }
            .map { group in
                PhotoDuplicateGroup(
                    album: group[0].album,
                    baseTitle: Self.duplicateBaseTitle(group[0].title),
                    photos: Self.pinnedFirst(group)
                )
            }
            .sorted {
                if $0.count != $1.count { return $0.count > $1.count }
                if $0.album != $1.album { return $0.album < $1.album }
                return $0.baseTitle < $1.baseTitle
            }
    }

    public var duplicateCandidateGroupCount: Int { duplicateCandidateGroups().count }
    public var duplicateCandidateExtraCount: Int {
        duplicateCandidateGroups().reduce(0) { $0 + $1.extraCount }
    }
    public var duplicateCandidateSummaryText: String {
        duplicateCandidateGroupCount == 0
            ? "중복 후보 없음"
            : "중복 후보 \(duplicateCandidateGroupCount)묶음 · 정리하면 \(duplicateCandidateExtraCount)개 줄일 수 있어요"
    }

    static func duplicateBaseTitle(_ title: String) -> String {
        var value = title
            .split(whereSeparator: { $0.isWhitespace })
            .joined(separator: " ")
            .lowercased()
        var changed = true
        while changed {
            changed = false
            for suffix in [" 복사본", " copy", "-복사본", "-copy"] where value.hasSuffix(suffix) {
                value = String(value.dropLast(suffix.count)).trimmingCharacters(in: .whitespaces)
                changed = true
            }
            if value.hasSuffix(")"), let open = value.lastIndex(of: "(") {
                let inside = value[value.index(after: open)..<value.index(before: value.endIndex)]
                if !inside.isEmpty, inside.allSatisfy({ $0.isNumber }) {
                    value = String(value[..<open]).trimmingCharacters(in: .whitespaces)
                    changed = true
                }
            }
        }
        return value
    }
}
