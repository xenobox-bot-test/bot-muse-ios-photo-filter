import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class UndoRedoButtonsTests: XCTestCase {
    func testUndoRedoButtons() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        editor.rotate()
        XCTAssertTrue(editor.undo())
        XCTAssertEqual(editor.quarterTurns, 0)
        XCTAssertTrue(editor.redo())
        XCTAssertEqual(editor.quarterTurns, 1)
    }
}
