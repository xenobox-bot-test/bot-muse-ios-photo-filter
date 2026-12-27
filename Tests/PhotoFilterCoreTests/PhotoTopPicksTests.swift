import XCTest
@testable import PhotoFilterCore

final class PhotoTopPicksTests: XCTestCase {
    func testPicksPinnedAndHighRatedActivePhotosOnly() {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "낮은 별점", album: "여행", rating: 3),
            PhotoItem(title: "높은 별점", album: "여행", rating: 5),
            PhotoItem(title: "고정한 사진", album: "가족", rating: 1, isPinned: true),
            PhotoItem(title: "보관한 사진", album: "여행", rating: 5, isArchived: true),
        ])
        XCTAssertEqual(PhotoTopPicks.picks(from: library).map(\.title), ["고정한 사진", "높은 별점"])
    }

    func testSortsByRatingThenTitleAndRespectsLimit() {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "다", album: "A", rating: 4),
            PhotoItem(title: "가", album: "A", rating: 4),
            PhotoItem(title: "나", album: "A", rating: 5),
        ])
        XCTAssertEqual(PhotoTopPicks.picks(from: library, limit: 2).map(\.title), ["나", "가"])
        XCTAssertTrue(PhotoTopPicks.picks(from: library, limit: 0).isEmpty)
        XCTAssertTrue(PhotoTopPicks.picks(from: library, limit: -3).isEmpty)
    }

    func testMinimumRatingThresholdAndSummaryText() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "사진", album: "A", rating: 3)])
        XCTAssertTrue(PhotoTopPicks.picks(from: library).isEmpty)
        XCTAssertEqual(PhotoTopPicks.picks(from: library, minimumRating: 3).count, 1)
        XCTAssertTrue(PhotoTopPicks.summaryText(for: []).contains("아직 없어요"))
        XCTAssertEqual(PhotoTopPicks.summaryText(for: PhotoTopPicks.picks(from: library, minimumRating: 3)), "베스트 사진 1개")
    }

    func testRowTextShowsPinAndRating() {
        let photo = PhotoItem(title: "노을", album: "바다", rating: 5, isPinned: true)
        XCTAssertEqual(PhotoTopPicks.rowText(for: photo), "노을 · 바다 · 별점 5점 · 고정됨")
    }
}
