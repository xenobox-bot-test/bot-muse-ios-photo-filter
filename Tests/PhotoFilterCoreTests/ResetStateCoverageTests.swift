import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ResetStateCoverageTests: XCTestCase {
    func testResetRestoresEditedStateAndComparison() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 80, height: 60)))
        editor.applyPreset(.mono)
        editor.rotate()
        editor.cropToCenterSquare()
        editor.setComparisonFraction(0.2)
        XCTAssertTrue(editor.hasEdits)
        XCTAssertTrue(editor.reset())
        XCTAssertFalse(editor.hasEdits)
        XCTAssertEqual(editor.comparisonFraction, 0.5, accuracy: 0.0001)
        XCTAssertFalse(editor.reset())
    }
}
