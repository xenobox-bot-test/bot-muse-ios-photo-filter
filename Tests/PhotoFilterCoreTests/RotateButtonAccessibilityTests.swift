import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RotateButtonAccessibilityTests: XCTestCase {
    func testRotationAccessibilityTextTracksTurns() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertFalse(model.rotationAccessibilityText.isEmpty)
        model.rotate()
        XCTAssertTrue(model.rotationAccessibilityText.contains("90"))
    }
}
