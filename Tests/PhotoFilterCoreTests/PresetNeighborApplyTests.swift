import CoreImage
import XCTest
@testable import PhotoFilterCore
@MainActor final class PresetNeighborApplyTests: XCTestCase {
    func testNextAndPreviousStayInCategory() {
        let editor = PhotoEditorModel(original: CIImage(color: CIColor(red: 0.2, green: 0.4, blue: 0.6)).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 6)))
        editor.applyPreset(.oak, intensity: 0.5)
        editor.applyNextPresetInCategory()
        XCTAssertEqual(editor.lastAppliedPreset?.category, .tree)
        XCTAssertNotEqual(editor.lastAppliedPreset, .oak)
        editor.applyPreviousPresetInCategory()
        XCTAssertEqual(editor.lastAppliedPreset, .oak)
    }
}
