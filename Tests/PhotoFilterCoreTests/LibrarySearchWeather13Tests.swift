import XCTest
@testable import PhotoFilterCore
final class LibrarySearchWeather13Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("nature").count, 1) } }
