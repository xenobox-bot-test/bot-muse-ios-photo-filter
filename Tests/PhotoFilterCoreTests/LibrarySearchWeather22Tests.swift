import XCTest
@testable import PhotoFilterCore
final class LibrarySearchWeather22Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("oak_trees").count, 1) } }
