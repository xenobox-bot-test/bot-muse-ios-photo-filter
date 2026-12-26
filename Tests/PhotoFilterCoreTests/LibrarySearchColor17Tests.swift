import XCTest
@testable import PhotoFilterCore
final class LibrarySearchColor17Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("trees nature oak").count, 1) } }
