import XCTest
@testable import PhotoFilterCore
final class TagHashPrefixTests: XCTestCase {
    func testHash() {
        XCTAssertEqual(PhotoItem(title: "Oak", album: "Trees", tags: ["#Nature"]).tags, ["nature"])
    }
}
