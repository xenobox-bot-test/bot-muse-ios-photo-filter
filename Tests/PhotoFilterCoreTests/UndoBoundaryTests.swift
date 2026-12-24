import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class UndoBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testUndoReportsUnavailable() {
        XCTAssertFalse(editor().undo())
    }

    func testRedoReportsUnavailable() {
        XCTAssertFalse(editor().redo())
    }

    func testUndoAndRedoReportSuccess() {
        let editor = editor()
        editor.applySettings(FilterSettings(exposure: 1, contrast: 1, saturation: 1))
        XCTAssertTrue(editor.undo())
        XCTAssertTrue(editor.redo())
    }
}
