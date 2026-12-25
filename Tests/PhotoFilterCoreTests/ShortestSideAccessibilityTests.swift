import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShortestSideAccessibilityTests: XCTestCase {
    func testShortestSideAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.shortestSideAccessibilityText, "사진 짧은 변, 짧은 변 2")
    }
}
