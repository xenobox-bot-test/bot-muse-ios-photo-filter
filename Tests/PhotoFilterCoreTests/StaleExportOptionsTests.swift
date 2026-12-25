import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class StaleExportOptionsTests: XCTestCase {
    private func exportedEditor() -> PhotoEditorModel {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertTrue(editor.exportToFile(format: .jpeg(quality: editor.jpegQuality), directory: FileManager.default.temporaryDirectory))
        XCTAssertNotNil(editor.exportedPhoto)
        return editor
    }

    func testChangingJPEGQualityClearsStaleExport() {
        let editor = exportedEditor()
        editor.setJPEGQuality(0.5)
        XCTAssertNil(editor.exportedPhoto)
    }

    func testChangingExportBaseNameClearsStaleExport() {
        let editor = exportedEditor()
        editor.setExportBaseName("새 이름")
        XCTAssertNil(editor.exportedPhoto)
    }

    func testUnchangedExportOptionsKeepExport() {
        let editor = exportedEditor()
        editor.setJPEGQuality(editor.jpegQuality)
        editor.setExportBaseName(editor.exportBaseName)
        XCTAssertNotNil(editor.exportedPhoto)
    }
}
