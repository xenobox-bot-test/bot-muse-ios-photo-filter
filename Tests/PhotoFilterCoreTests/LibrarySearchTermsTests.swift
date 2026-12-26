import XCTest
@testable import PhotoFilterCore
final class LibrarySearchTermsTests: XCTestCase {
    func testAllTermsMustMatch() {
        let library = PhotoLibrary(photos: [PhotoItem(title: "Oak", album: "Trees", tags: ["nature"]), PhotoItem(title: "Pine", album: "Trees", tags: ["city"])])
        XCTAssertEqual(library.search("trees nature").map(\.title), ["Oak"])
    }
}
