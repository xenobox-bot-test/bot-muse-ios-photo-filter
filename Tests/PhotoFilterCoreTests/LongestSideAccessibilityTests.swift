import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LongestSideAccessibilityTests: XCTestCase {
    func testLongestSideAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.longestSideAccessibilityText, "사진 긴 변, 긴 변 3")
    }
}
