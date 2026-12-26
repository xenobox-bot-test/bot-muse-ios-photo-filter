import XCTest
@testable import PhotoFilterCore
final class LibrarySearchAnimal22Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("OAK").count, 1) } }
