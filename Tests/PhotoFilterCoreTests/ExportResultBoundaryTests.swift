import CoreImage
import Foundation
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExportResultBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testInitialExportState() {
        let editor = editor()
        XCTAssertFalse(editor.hasExportedPhoto)
        XCTAssertFalse(editor.hasExportError)
    }

    func testExportStateAfterSuccess() {
        let editor = editor()
        editor.exportToFile(format: .png, directory: FileManager.default.temporaryDirectory, baseName: "test")
        XCTAssertTrue(editor.hasExportedPhoto)
    }

    func testExportStateAfterFailure() {
        let editor = editor()
        editor.exportToFile(format: .png, directory: URL(string: "https://example.com")!, baseName: "test")
        XCTAssertTrue(editor.hasExportError)
    }
}
