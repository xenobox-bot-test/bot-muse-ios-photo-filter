import XCTest
@testable import PhotoFilterCore
final class LibrarySearchPerson20Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("nature oak trees").count, 1) } }
