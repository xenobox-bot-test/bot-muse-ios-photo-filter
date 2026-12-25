import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RotateButtonTitleTests: XCTestCase {
    func testRotateButtonsShowCurrentDegree() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.rotateRightButtonTitle, "오른쪽 회전")
        model.rotate()
        XCTAssertEqual(model.rotateRightButtonTitle, "오른쪽 회전 90°")
        XCTAssertEqual(model.rotateLeftButtonTitle, "왼쪽 회전 90°")
    }
}
