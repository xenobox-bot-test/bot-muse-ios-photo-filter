import XCTest
@testable import PhotoFilterCore
final class LibrarySearchMixedCaseTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("oAk TrEeS NaTuRe").count, 1)
    }
}
