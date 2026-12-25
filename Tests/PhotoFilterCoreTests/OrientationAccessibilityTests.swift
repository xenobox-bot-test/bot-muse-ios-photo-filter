import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class OrientationAccessibilityTests: XCTestCase {
    func testOrientationAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.orientationAccessibilityText, "사진 방향, 가로 사진")
    }
}
