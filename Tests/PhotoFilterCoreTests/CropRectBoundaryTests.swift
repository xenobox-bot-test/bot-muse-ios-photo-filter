import CoreGraphics
import Foundation
import XCTest
@testable import PhotoFilterCore

final class CropRectBoundaryTests: XCTestCase {
    func testNegativeSizeCropRectIsStandardized() {
        let state = EditState(cropRect: CGRect(x: 30, y: 20, width: -10, height: -5))
        XCTAssertEqual(state.cropRect, CGRect(x: 20, y: 15, width: 10, height: 5))
    }

    func testNonFiniteCropRectIsRemoved() {
        XCTAssertNil(EditState(cropRect: CGRect(x: 0, y: 0, width: CGFloat.nan, height: 10)).cropRect)
        XCTAssertNil(EditState(cropRect: CGRect(x: 0, y: 0, width: CGFloat.infinity, height: 10)).cropRect)
    }

    func testEmptyCropRectIsRemoved() {
        XCTAssertNil(EditState(cropRect: CGRect(x: 0, y: 0, width: 0, height: 10)).cropRect)
    }

    func testDecodedCropRectIsSanitized() throws {
        let json = Data(#"{"cropRect":[[30,20],[-10,-5]],"quarterTurns":5}"#.utf8)
        let state = try JSONDecoder().decode(EditState.self, from: json)
        XCTAssertEqual(state.cropRect, CGRect(x: 20, y: 15, width: 10, height: 5))
        XCTAssertEqual(state.quarterTurns, 1)
        XCTAssertEqual(state.settings, .identity)
    }
}
