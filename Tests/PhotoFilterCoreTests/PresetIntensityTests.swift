import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PresetIntensityTests: XCTestCase {
    func testHalfIntensitySoftensCinematicPreset() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 20, height: 20)))
        XCTAssertTrue(editor.applyPreset(.cinematic, intensity: 0.5))
        XCTAssertEqual(editor.settings, FilterSettings(exposure: -0.05, contrast: 1.125, saturation: 0.875))
        XCTAssertNil(editor.currentPreset)
        XCTAssertTrue(editor.applyPreset(.cinematic, intensity: 2))
        XCTAssertEqual(editor.currentPreset, .cinematic)
        XCTAssertTrue(editor.applyPreset(.cinematic, intensity: 0))
        XCTAssertTrue(editor.settings.isIdentity)
    }
}
