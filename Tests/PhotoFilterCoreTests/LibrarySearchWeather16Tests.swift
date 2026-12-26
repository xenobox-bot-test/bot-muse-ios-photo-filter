import XCTest
@testable import PhotoFilterCore
final class LibrarySearchWeather16Tests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("oak nature trees").count, 1) } }
