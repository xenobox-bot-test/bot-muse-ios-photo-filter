import XCTest
@testable import PhotoFilterCore
final class LibrarySearchLeadingSeparatorTests: XCTestCase {
    func testLeadingSeparatorIgnored() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search(",trees").count, 1)
    }
}
