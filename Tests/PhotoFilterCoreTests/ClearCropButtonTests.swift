import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearCropButtonTests: XCTestCase {
    func testClearCropRestoresFullFrame() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 160, height: 90)))
        _ = editor.cropToCenterSquare()
        XCTAssertTrue(editor.clearCrop())
        XCTAssertFalse(editor.clearCrop())
    }
}
