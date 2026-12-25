import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SideDifferenceAccessibilityTests: XCTestCase {
    func testSideDifferenceAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.sideDifferenceAccessibilityText, "사진 가로세로 차, 가로세로 차 1")
    }
}
