import XCTest
@testable import PhotoFilterCore
final class LibrarySearchDate21Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("nature trees").count, 1) } }
