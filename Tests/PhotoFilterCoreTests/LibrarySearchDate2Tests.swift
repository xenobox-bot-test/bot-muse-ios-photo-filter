import XCTest
@testable import PhotoFilterCore
final class LibrarySearchDate2Tests: XCTestCase { func testSearch() { var library = PhotoLibrary(); library.add(title: "Oak", album: "Nature", tagsText: "trees"); XCTAssertEqual(library.search("oak").count, 1) } }
