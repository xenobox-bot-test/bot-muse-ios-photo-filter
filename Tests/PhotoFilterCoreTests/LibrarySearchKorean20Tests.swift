import XCTest
@testable import PhotoFilterCore
final class LibrarySearchKorean20Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("trees oak nature").count, 1) } }
