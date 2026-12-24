import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ResetBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testResetRestoresComparison() {
        let editor = editor()
        editor.setComparisonFraction(0.1)
        editor.reset()
        XCTAssertEqual(editor.comparisonFraction, 0.5)
    }

    func testResetClearsExport() {
        let editor = editor()
        editor.exportToFile(format: .png, directory: FileManager.default.temporaryDirectory)
        XCTAssertNotNil(editor.exportedPhoto)
        editor.reset()
        XCTAssertNil(editor.exportedPhoto)
    }

    func testResetClearsError() {
        let editor = editor()
        editor.exportToFile(format: .png, directory: URL(string: "https://example.com")!)
        XCTAssertNotNil(editor.exportErrorMessage)
        editor.reset()
        XCTAssertNil(editor.exportErrorMessage)
    }
}
