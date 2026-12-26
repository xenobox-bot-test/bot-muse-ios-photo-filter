import XCTest
@testable import PhotoFilterCore
final class LibrarySearchNumber2Tests: XCTestCase { func testSearch() { var library = PhotoLibrary(); library.add(title: "Oak", album: "Nature", tagsText: "trees"); XCTAssertEqual(library.search("oak trees").count, 1) } }
