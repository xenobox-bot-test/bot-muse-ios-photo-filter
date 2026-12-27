import XCTest
@testable import PhotoFilterCore

final class PhotoLibraryCombinedSearchTests: XCTestCase {
    private func library() -> PhotoLibrary {
        PhotoLibrary(photos: [
            PhotoItem(title: "노을 바다", album: "여행", tags: ["바다", "노을"], rating: 5),
            PhotoItem(title: "노을 산", album: "등산", tags: ["산", "노을"], isPinned: true),
            PhotoItem(title: "아침 바다", album: "여행", tags: ["바다"]),
            PhotoItem(title: "노을 보관", album: "여행", tags: ["노을"], isArchived: true),
        ])
    }

    func testQueryAndAlbumNarrowTogether() {
        let result = library().filteredPhotos(query: "노을", album: "여행", tag: nil)
        XCTAssertEqual(result.map(\.title), ["노을 바다"])
    }

    func testQueryAndTagNarrowTogether() {
        let result = library().filteredPhotos(query: "노을", album: nil, tag: "바다")
        XCTAssertEqual(result.map(\.title), ["노을 바다"])
    }

    func testArchivedExcludedUnlessRequested() {
        XCTAssertEqual(library().filteredPhotos(query: "노을", album: nil, tag: nil).count, 2)
        XCTAssertEqual(library().filteredPhotos(query: "노을", album: nil, tag: nil, includeArchived: true).count, 3)
    }

    func testPinnedPhotoStaysFirst() {
        let result = library().filteredPhotos(query: "노을", album: nil, tag: nil)
        XCTAssertEqual(result.first?.title, "노을 산")
    }

    func testEmptyQueryKeepsAlbumAndTagScope() {
        let result = library().filteredPhotos(query: "  ", album: "여행", tag: "바다")
        XCTAssertEqual(Set(result.map(\.title)), ["노을 바다", "아침 바다"])
    }

    func testSummaryAndEmptyMessages() {
        XCTAssertEqual(library().searchResultSummaryText(query: "노을", album: "여행", tag: nil), "검색 결과 1개")
        XCTAssertEqual(library().searchResultSummaryText(query: "", album: nil, tag: nil), "사진 3개")
        XCTAssertEqual(library().searchEmptyMessage(query: "없는검색어", album: nil, tag: nil), "조건에 맞는 사진이 없어요. 검색어나 앨범·태그를 바꿔 보세요")
        XCTAssertEqual(PhotoLibrary().searchEmptyMessage(query: "", album: nil, tag: nil), "아직 사진이 없어요. 사진을 추가하면 여기에 보여요")
        XCTAssertEqual(library().searchEmptyMessage(query: "노을", album: nil, tag: nil), "")
    }
}
