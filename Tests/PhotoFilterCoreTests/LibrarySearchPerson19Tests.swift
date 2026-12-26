import XCTest
@testable import PhotoFilterCore
final class LibrarySearchPerson19Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("nature trees").count, 1) } }
