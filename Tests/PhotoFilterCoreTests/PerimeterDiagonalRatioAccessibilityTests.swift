import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterDiagonalRatioAccessibilityTests: XCTestCase {
    func testPerimeterDiagonalRatioAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.perimeterDiagonalRatioAccessibilityText, "사진 둘레 대각선 비율, 둘레 대 대각선 2.77:1")
    }
}
