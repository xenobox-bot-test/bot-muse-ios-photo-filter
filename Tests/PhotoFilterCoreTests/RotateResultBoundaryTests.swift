import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RotateResultBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRotateByTwo() {
        XCTAssertEqual(editor().rotate(by: 2), 2)
    }

    func testRotateBackward() {
        XCTAssertEqual(editor().rotate(by: -1), 3)
    }

    func testRotateByFullTurn() {
        XCTAssertEqual(editor().rotate(by: 4), 0)
    }
}
