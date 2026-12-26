import XCTest
@testable import PhotoFilterCore
final class LibraryAlbumsTests: XCTestCase {
    func testValue() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.albums, ["Trees"])
    }
}
