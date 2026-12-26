import XCTest
@testable import PhotoFilterCore
final class LibrarySearchCity2Tests: XCTestCase { func testSearch() { var library = PhotoLibrary(); library.add(title: "Oak", album: "Nature", tagsText: "trees"); XCTAssertEqual(library.search("trees oak").count, 1) } }
