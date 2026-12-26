import XCTest
@testable import PhotoFilterCore
final class LibrarySearchWeather10Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("oak").count, 1) } }
