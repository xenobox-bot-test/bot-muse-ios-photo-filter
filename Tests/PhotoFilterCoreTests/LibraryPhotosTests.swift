import XCTest
@testable import PhotoFilterCore
final class LibraryPhotosTests: XCTestCase {
    func testValue() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.photos.count, 1)
    }
}
