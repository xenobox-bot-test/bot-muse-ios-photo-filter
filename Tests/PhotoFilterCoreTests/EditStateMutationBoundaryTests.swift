import CoreGraphics
import XCTest
@testable import PhotoFilterCore

final class EditStateMutationBoundaryTests: XCTestCase {
    func testCropMutationIsStandardized() {
        var state = EditState()
        state.cropRect = CGRect(x: 30, y: 20, width: -10, height: -5)
        XCTAssertEqual(state.cropRect, CGRect(x: 20, y: 15, width: 10, height: 5))
    }

    func testInvalidCropMutationIsRemoved() {
        var state = EditState(cropRect: CGRect(x: 0, y: 0, width: 10, height: 10))
        state.cropRect = CGRect(x: 0, y: 0, width: CGFloat.nan, height: 10)
        XCTAssertNil(state.cropRect)
    }

    func testNestedSettingsMutationIsClamped() {
        var state = EditState()
        state.settings.exposure = 99
        state.settings.contrast = .nan
        state.settings.saturation = -99
        XCTAssertEqual(state.settings, FilterSettings(exposure: 2, contrast: 1, saturation: 0))
    }
}
