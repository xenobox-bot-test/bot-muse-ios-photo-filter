import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ScaledPresetSelectedTests: XCTestCase {
    func testScaledPresetCountsAsSelected() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 0.5)
        XCTAssertNil(model.currentPreset)
        XCTAssertTrue(model.isPresetSelected(.vivid))
        XCTAssertFalse(model.isPresetSelected(.mono))
        model.updateSettings { $0.exposure += 0.1 }
        XCTAssertFalse(model.isPresetSelected(.vivid))
    }
}
