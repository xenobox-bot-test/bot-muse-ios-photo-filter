import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ManualEditClearsLastPresetTests: XCTestCase {
    func testManualSliderEditClearsLastPresetAndStaleExport() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 0.5)
        XCTAssertTrue(model.exportToFile(format: .png))
        model.updateSettings { $0.exposure += 0.1 }
        XCTAssertNil(model.lastAppliedPreset)
        XCTAssertNil(model.exportedPhoto)
        XCTAssertEqual(model.currentPresetText, "현재 필터: 직접 조정")
    }

    func testNoChangeManualEditKeepsLastPreset() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 0.5)
        model.updateSettings { _ in }
        XCTAssertEqual(model.lastAppliedPreset, .vivid)
    }
}
