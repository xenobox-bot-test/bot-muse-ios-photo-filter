import XCTest
@testable import PhotoFilterCore
final class LibrarySearchSeason43Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("oak trees").count, 1) } }
