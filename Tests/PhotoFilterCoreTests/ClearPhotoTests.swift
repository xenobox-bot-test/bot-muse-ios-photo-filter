import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearPhotoTests: XCTestCase {
    func testClearRemovesEditorAndError() {
        let model = PhotoSelectionModel()
        XCTAssertFalse(model.clear())
        XCTAssertFalse(model.load(data: Data()))
        XCTAssertTrue(model.hasError)
        XCTAssertTrue(model.clear())
        XCTAssertFalse(model.hasError)
        XCTAssertFalse(model.hasEditor)
    }
}
