import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalRatioDifferenceAccessibilityTests: XCTestCase {
    func testDiagonalRatioDifferenceAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.diagonalRatioDifferenceAccessibilityText, "사진 대각선 비율 차이, 대각선 비율 차이 0.28")
    }
}
