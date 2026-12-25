import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RotateOverflowTests: XCTestCase {
    func testRotateByExtremeTurnsDoesNotOverflow() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(editor.rotate(), 1)
        XCTAssertEqual(editor.rotate(by: Int.max), 0)
        XCTAssertEqual(editor.rotate(by: Int.min), 0)
        XCTAssertEqual(editor.rotationDegreeText, "0°")
    }
}
