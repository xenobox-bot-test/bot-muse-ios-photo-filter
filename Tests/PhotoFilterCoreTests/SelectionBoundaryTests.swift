import XCTest
@testable import PhotoFilterCore

@MainActor
final class SelectionBoundaryTests: XCTestCase {
    func testClearReportsEmpty() {
        XCTAssertFalse(PhotoSelectionModel().clear())
    }

    func testClearReportsError() {
        let model = PhotoSelectionModel()
        model.load(data: Data())
        XCTAssertTrue(model.clear())
        XCTAssertNil(model.errorMessage)
    }

    func testLoadFailureKeepsEditorEmpty() {
        let model = PhotoSelectionModel()
        XCTAssertFalse(model.load(data: Data("broken".utf8)))
        XCTAssertNil(model.editor)
    }
}
