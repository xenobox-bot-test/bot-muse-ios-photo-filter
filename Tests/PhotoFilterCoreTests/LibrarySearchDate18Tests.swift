import XCTest
@testable import PhotoFilterCore
final class LibrarySearchDate18Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("trees oak").count, 1) } }
