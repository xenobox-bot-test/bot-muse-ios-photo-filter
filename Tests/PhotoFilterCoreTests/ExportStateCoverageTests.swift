import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportStateCoverageTests: XCTestCase {
    func testExportStateClearsAfterEditAndClearExport() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 16, height: 16)))
        XCTAssertFalse(editor.hasExportedPhoto)
        XCTAssertFalse(editor.hasExportError)
        XCTAssertNotNil(editor.exportToFile(format: .png, directory: FileManager.default.temporaryDirectory, baseName: "state"))
        XCTAssertTrue(editor.hasExportedPhoto)
        editor.applyPreset(.vivid)
        XCTAssertFalse(editor.hasExportedPhoto)
        XCTAssertFalse(editor.clearExport())
    }
}
