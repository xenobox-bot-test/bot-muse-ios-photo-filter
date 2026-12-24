import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class EditedStateBoundaryTests: XCTestCase {
    func testHasEditsTracksSettingsRotationCropAndReset() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 100, height: 80)))
        XCTAssertFalse(editor.hasEdits)
        editor.applyPreset(.vivid)
        XCTAssertTrue(editor.hasEdits)
        editor.reset()
        XCTAssertFalse(editor.hasEdits)
        editor.rotate()
        XCTAssertTrue(editor.hasEdits)
        editor.reset()
        editor.cropToCenterSquare()
        XCTAssertTrue(editor.hasEdits)
        editor.clearCrop()
        XCTAssertFalse(editor.hasEdits)
    }
}
