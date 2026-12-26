import XCTest
@testable import PhotoFilterCore
final class LibrarySearchWeather2Tests: XCTestCase { func testSearch() { var library = PhotoLibrary(); library.add(title: "Oak", album: "Nature", tagsText: "trees"); XCTAssertEqual(library.search("nature").count, 1) } }
