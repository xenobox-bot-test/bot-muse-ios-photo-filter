import XCTest
@testable import PhotoFilterCore

final class LibrarySearchCoverageReviewTests: XCTestCase {
    func testKoreanTermsAcrossTitleAlbumAndTag() {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "제주 바다", album: "여름 여행", tags: ["노을"]),
            PhotoItem(title: "서울 야경", album: "도시", tags: ["밤"])
        ])
        XCTAssertEqual(library.search("제주 여름 #노을").map(\.title), ["제주 바다"])
        XCTAssertEqual(library.search("제주 밤").count, 0)
    }

    func testEmojiAndAccentExactMatch() {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "바다 🌊", album: "Nature", tags: ["wave"]),
            PhotoItem(title: "Café Morning", album: "City", tags: ["coffee"])
        ])
        XCTAssertEqual(library.search("🌊 wave").map(\.title), ["바다 🌊"])
        XCTAssertEqual(library.search("café coffee").map(\.title), ["Café Morning"])
    }

    func testNumberAndDateTerms() {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "Trip 2026 12 27", album: "Archive", tags: ["winter"]),
            PhotoItem(title: "Trip 2025 12 27", album: "Archive", tags: ["winter"])
        ])
        XCTAssertEqual(library.search("2026-12-27").map(\.title), ["Trip 2026 12 27"])
    }

    func testArchivedExcludedUnlessRequestedAndPinnedFirst() {
        let library = PhotoLibrary(photos: [
            PhotoItem(title: "Oak Plain", album: "Nature", tags: ["trees"]),
            PhotoItem(title: "Oak Pinned", album: "Nature", tags: ["trees"], isPinned: true),
            PhotoItem(title: "Oak Archived", album: "Nature", tags: ["trees"], isArchived: true)
        ])
        XCTAssertEqual(library.search("oak").map(\.title), ["Oak Pinned", "Oak Plain"])
        XCTAssertEqual(library.search("oak", includeArchived: true).count, 3)
        XCTAssertEqual(library.search("").first?.title, "Oak Pinned")
    }
}
