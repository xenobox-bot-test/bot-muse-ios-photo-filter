import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LivePresetIntensityTests: XCTestCase {
    func testIntensityChangeReappliesLastPreset() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 1)
        XCTAssertTrue(model.reapplyLastPreset(intensity: 0.5))
        XCTAssertEqual(model.settings, FilterPreset.vivid.settings.scaled(by: 0.5))
        XCTAssertEqual(model.lastAppliedPreset, .vivid)
        XCTAssertTrue(model.reapplyLastPreset(intensity: 0))
        XCTAssertTrue(model.settings.isIdentity)
    }

    func testManualEditStopsLiveReapply() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 1)
        model.applySettings(FilterSettings(exposure: 0.5, contrast: 1, saturation: 1))
        XCTAssertFalse(model.reapplyLastPreset(intensity: 0.5))
        XCTAssertEqual(model.settings.exposure, 0.5, accuracy: 0.0001)
    }

    func testNoPresetMeansNoReapply() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertFalse(model.reapplyLastPreset(intensity: 0.5))
        XCTAssertTrue(model.settings.isIdentity)
    }
}
