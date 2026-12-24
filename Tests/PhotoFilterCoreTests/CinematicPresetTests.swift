import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CinematicPresetTests: XCTestCase {
    func testCinematicPresetIsSelectableAndDistinct() {
        XCTAssertEqual(FilterPreset.cinematic.displayName, "시네마틱")
        XCTAssertEqual(FilterPreset.cinematic.settings, FilterSettings(exposure: -0.1, contrast: 1.25, saturation: 0.75))
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 20, height: 20)))
        XCTAssertTrue(editor.applyPreset(.cinematic))
        XCTAssertEqual(editor.currentPreset, .cinematic)
        XCTAssertTrue(editor.hasEdits)
    }
}
