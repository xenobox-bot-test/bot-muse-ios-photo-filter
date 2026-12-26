import XCTest
@testable import PhotoFilterCore
final class LibrarySearchFood5Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("oak").count, 1) } }
