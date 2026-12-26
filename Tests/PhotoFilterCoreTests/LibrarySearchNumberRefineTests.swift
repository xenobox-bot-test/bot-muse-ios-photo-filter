import XCTest
@testable import PhotoFilterCore
final class LibrarySearchNumberRefineTests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("nature").count, 1) } }
