import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class CurrentPresetCheckmarkTests: XCTestCase {
    func testAppliedPresetBecomesCurrent() {
        let editor = PhotoEditorModel(original: CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 4, height: 4)))
        editor.applyPreset(.vivid, intensity: 1)
        XCTAssertEqual(editor.currentPreset, .vivid)
    }
}
