import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ClearExportErrorButtonTests: XCTestCase {
    func testClearExportErrorAfterFailure() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("not-a-directory")
        XCTAssertFalse(editor.exportToFile(format: .png, directory: file))
        XCTAssertTrue(editor.hasExportError)
        XCTAssertTrue(editor.clearExportError())
        XCTAssertFalse(editor.hasExportError)
    }
}
