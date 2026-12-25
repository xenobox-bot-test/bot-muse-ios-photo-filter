import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShareDifferenceAccessibilityTests: XCTestCase {
    func testShareDifferenceAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.shareDifferenceAccessibilityText, "사진 비중 차, 비중 차 20.0%")
    }
}
