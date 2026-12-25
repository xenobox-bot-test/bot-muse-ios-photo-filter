import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DimensionAccessibilityTests: XCTestCase {
    func testDimensionAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 2, height: 3))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.dimensionAccessibilityText, "사진 치수, 2 x 3")
    }
}
