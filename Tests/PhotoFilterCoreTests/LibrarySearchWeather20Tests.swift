import XCTest
@testable import PhotoFilterCore
final class LibrarySearchWeather20Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("nature trees").count, 1) } }
