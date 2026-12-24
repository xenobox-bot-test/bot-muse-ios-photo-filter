import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class EditorErrorBoundaryTests: XCTestCase {
    func testClearExportErrorOnlyClearsError() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 16, height: 16)))
        XCTAssertFalse(editor.clearExportError())
        XCTAssertFalse(editor.exportToFile(format: .png, directory: URL(string: "https://example.com")!, baseName: "bad"))
        XCTAssertTrue(editor.hasExportError)
        XCTAssertTrue(editor.clearExportError())
        XCTAssertFalse(editor.hasExportError)
        XCTAssertFalse(editor.clearExportError())
    }
}
