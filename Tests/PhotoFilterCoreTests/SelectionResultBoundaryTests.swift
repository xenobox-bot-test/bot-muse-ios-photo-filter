import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SelectionResultBoundaryTests: XCTestCase {
    func testInitialSelectionState() {
        let model = PhotoSelectionModel()
        XCTAssertFalse(model.hasEditor)
        XCTAssertFalse(model.hasError)
    }

    func testSelectionErrorState() {
        let model = PhotoSelectionModel()
        model.load(data: Data())
        XCTAssertTrue(model.hasError)
    }

    func testSelectionClearState() {
        let model = PhotoSelectionModel()
        model.load(data: Data())
        model.clear()
        XCTAssertFalse(model.hasError)
    }
}
