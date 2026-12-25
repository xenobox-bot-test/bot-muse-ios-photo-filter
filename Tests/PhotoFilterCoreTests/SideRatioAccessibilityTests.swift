import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SideRatioAccessibilityTests: XCTestCase {
    func testSideRatioAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.sideRatioAccessibilityText, "사진 변 비율, 긴 변 대 짧은 변 1.50:1")
    }
}
