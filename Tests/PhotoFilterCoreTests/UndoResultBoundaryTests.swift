import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class UndoResultBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testInitialHistoryCounts() {
        let editor = editor()
        XCTAssertEqual(editor.undoCount, 0)
        XCTAssertEqual(editor.redoCount, 0)
    }

    func testHistoryCountsAfterEdit() {
        let editor = editor()
        editor.applySettings(FilterSettings(exposure: 1, contrast: 1, saturation: 1))
        XCTAssertEqual(editor.undoCount, 1)
    }

    func testHistoryCountsAfterUndo() {
        let editor = editor()
        editor.applySettings(FilterSettings(exposure: 1, contrast: 1, saturation: 1))
        editor.undo()
        XCTAssertEqual(editor.redoCount, 1)
    }
}
