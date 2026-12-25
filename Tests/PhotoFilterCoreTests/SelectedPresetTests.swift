import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SelectedPresetTests: XCTestCase {
    func testSelectedPresetTracksScaledAndManualStates() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.selectedPreset, .original)
        model.applyPreset(.sunset, intensity: 0.25)
        XCTAssertEqual(model.selectedPreset, .sunset)
        model.updateSettings { $0.saturation += 0.1 }
        XCTAssertNil(model.selectedPreset)
    }
}
