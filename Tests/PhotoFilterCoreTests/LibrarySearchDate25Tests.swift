import XCTest
@testable import PhotoFilterCore
final class LibrarySearchDate25Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("oak__trees").count, 1) } }
