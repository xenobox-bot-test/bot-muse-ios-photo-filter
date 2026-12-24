import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoSelectionBoundaryTests: XCTestCase {
    func testEmptyDataIsRejected() {
        let model = PhotoSelectionModel()
        XCTAssertFalse(model.load(data: Data()))
        XCTAssertEqual(model.errorMessage, "이미지를 읽을 수 없어요")
    }

    func testOversizedDataIsRejected() {
        let model = PhotoSelectionModel(maxDataBytes: 3)
        XCTAssertFalse(model.load(data: Data([0, 1, 2, 3])))
        XCTAssertNil(model.editor)
    }

    func testDataLimitIsBounded() {
        XCTAssertEqual(PhotoSelectionModel(maxDataBytes: 0).maxDataBytes, 1)
        XCTAssertEqual(PhotoSelectionModel(maxDataBytes: Int.max).maxDataBytes, 50_000_000)
    }
}
