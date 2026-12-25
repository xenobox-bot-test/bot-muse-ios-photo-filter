import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RotationAccessibilityTests: XCTestCase {
    func testRotationAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.rotationAccessibilityText, "회전, 0°")
    }
}
