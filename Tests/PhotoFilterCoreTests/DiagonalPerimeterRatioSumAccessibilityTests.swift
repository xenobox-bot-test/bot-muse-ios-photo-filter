import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalPerimeterRatioSumAccessibilityTests: XCTestCase {
    func testDiagonalPerimeterRatioSumAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.diagonalPerimeterRatioSumAccessibilityText, "사진 대각선 둘레 비율 합, 대각선 둘레 비율 합 1.89")
    }
}
