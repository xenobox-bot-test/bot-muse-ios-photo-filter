import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SideSumAccessibilityTests: XCTestCase {
    func testSideSumAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.sideSumAccessibilityText, "사진 가로세로 합, 가로세로 합 5")
    }
}
