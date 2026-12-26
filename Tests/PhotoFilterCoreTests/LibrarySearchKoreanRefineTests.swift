import XCTest
@testable import PhotoFilterCore
final class LibrarySearchKoreanRefineTests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("trees").count, 1) } }
