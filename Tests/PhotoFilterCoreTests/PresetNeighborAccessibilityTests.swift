import XCTest
import CoreImage
@testable import PhotoFilterCore
@MainActor
final class PresetNeighborAccessibilityTests: XCTestCase {
    func testTitlesAfterApply() {
        let editor = PhotoEditorModel(original: CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1)))
        editor.applyPreset(.vivid, intensity: 1)
        XCTAssertTrue(editor.previousPresetTitle.contains("원본"))
        XCTAssertTrue(editor.nextPresetTitle.contains("흑백"))
    }
}
