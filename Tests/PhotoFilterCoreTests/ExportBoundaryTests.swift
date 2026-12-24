import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testClearExportReportsEmpty() {
        XCTAssertFalse(editor().clearExport())
    }

    func testClearExportReportsPhoto() {
        let editor = editor()
        editor.exportToFile(format: .png)
        XCTAssertTrue(editor.clearExport())
        XCTAssertNil(editor.exportedPhoto)
    }

    func testClearExportReportsError() {
        let editor = editor()
        editor.exportToFile(format: .png, directory: URL(string: "https://example.com")!)
        XCTAssertTrue(editor.clearExport())
        XCTAssertNil(editor.exportErrorMessage)
    }
}
