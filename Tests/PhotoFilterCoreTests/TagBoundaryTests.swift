import XCTest
@testable import PhotoFilterCore

final class TagBoundaryTests: XCTestCase {
    func testTagsAreTrimmedLowercasedAndDeduplicated() {
        let photo = PhotoItem(title: "바다", album: "여행", tags: [" Sea ", "sea", " ", "Beach"])
        XCTAssertEqual(photo.tags, ["beach", "sea"])
    }

    func testTagLengthIsBounded() {
        let photo = PhotoItem(title: "바다", album: "여행", tags: [String(repeating: "a", count: 50)])
        XCTAssertEqual(photo.tags.first?.count, 40)
    }

    func testTagCountIsBounded() {
        let photo = PhotoItem(title: "바다", album: "여행", tags: (0..<30).map { "tag\($0)" })
        XCTAssertEqual(photo.tags.count, 20)
        XCTAssertEqual(photo.tags.first, "tag0")
    }
}
