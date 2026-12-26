import XCTest
@testable import PhotoFilterCore
final class LibrarySearchEmojiRefineTests: XCTestCase { func testSearch() { let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Nature", tags: ["trees"])]); XCTAssertEqual(library.search("oak nature").count, 1) } }
