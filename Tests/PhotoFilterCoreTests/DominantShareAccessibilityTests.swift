import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DominantShareAccessibilityTests: XCTestCase {
    func testDominantShareAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.dominantShareAccessibilityText, "사진 긴 변 비중, 긴 변 비중 60.0%")
    }
}
