import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RotateLeftTests: XCTestCase {
    func testRotateLeftWrapsToThreeQuarterTurns() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(editor.rotate(by: -1), 3)
        XCTAssertEqual(editor.rotationDegreeText, "270°")
        XCTAssertEqual(editor.rotate(by: 1), 0)
    }
}
