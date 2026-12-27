import Foundation

extension PhotoLibrary {
    public func filteredPhotos(query: String, album: String?, tag: String?, includeArchived: Bool = false) -> [PhotoItem] {
        let scopedIDs = Set(photos(album: album, tag: tag, includeArchived: includeArchived).map(\.id))
        return search(query, includeArchived: includeArchived).filter { scopedIDs.contains($0.id) }
    }

    public func searchResultSummaryText(query: String, album: String?, tag: String?, includeArchived: Bool = false) -> String {
        let count = filteredPhotos(query: query, album: album, tag: tag, includeArchived: includeArchived).count
        let isFiltering = !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || album != nil || tag != nil
        return isFiltering ? "검색 결과 \(count)개" : "사진 \(count)개"
    }

    public func searchEmptyMessage(query: String, album: String?, tag: String?, includeArchived: Bool = false) -> String {
        guard filteredPhotos(query: query, album: album, tag: tag, includeArchived: includeArchived).isEmpty else { return "" }
        if photos.isEmpty { return "아직 사진이 없어요. 사진을 추가하면 여기에 보여요" }
        return "조건에 맞는 사진이 없어요. 검색어나 앨범·태그를 바꿔 보세요"
    }
}
