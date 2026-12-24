import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RotateBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRotateReportsQuarterTurns() {
        XCTAssertEqual(editor().rotate(), 1)
    }

    func testRotateWraps() {
        let editor = editor()
        for _ in 0..<3 { editor.rotate() }
        XCTAssertEqual(editor.rotate(), 0)
    }

    func testRotateRecordsHistory() {
        let editor = editor()
        editor.rotate()
        XCTAssertTrue(editor.canUndo)
    }
}
