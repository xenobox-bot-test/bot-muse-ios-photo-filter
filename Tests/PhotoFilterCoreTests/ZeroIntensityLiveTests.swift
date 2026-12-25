import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ZeroIntensityLiveTests: XCTestCase {
    func testZeroIntensityKeepsFilterSelectedAndRestores() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.sunset, intensity: 0.5)
        XCTAssertTrue(model.reapplyLastPreset(intensity: 0))
        XCTAssertEqual(model.settings, .identity)
        XCTAssertEqual(model.selectedPreset, .sunset)
        XCTAssertEqual(model.currentPresetText, "현재 필터: 노을 0%")
        XCTAssertTrue(model.reapplyLastPreset(intensity: 1))
        XCTAssertEqual(model.currentPresetText, "현재 필터: 노을")
    }
}
