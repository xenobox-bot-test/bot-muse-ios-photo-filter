import XCTest
@testable import PhotoFilterCore

@MainActor
final class SelectionErrorCoverageTests: XCTestCase {
    func testInvalidLoadSetsErrorAndClearRemovesIt() {
        let model = PhotoSelectionModel()
        XCTAssertFalse(model.hasError)
        XCTAssertFalse(model.load(data: Data([1, 2, 3])))
        XCTAssertTrue(model.hasError)
        XCTAssertTrue(model.clear())
        XCTAssertFalse(model.hasError)
        XCTAssertFalse(model.clear())
    }
}
