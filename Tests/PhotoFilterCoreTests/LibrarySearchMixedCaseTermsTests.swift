import XCTest
@testable import PhotoFilterCore
final class LibrarySearchMixedCaseTermsTests: XCTestCase {
    func testSearch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"])])
        XCTAssertEqual(library.search("TrEeS,NaTuRe").count, 1)
    }
}
