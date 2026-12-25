import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalPerimeterRatioAverageAccessibilityTests: XCTestCase {
    func testDiagonalPerimeterRatioAverageAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.diagonalPerimeterRatioAverageAccessibilityText, "사진 대각선 둘레 비율 평균, 대각선 둘레 비율 평균 0.94")
    }
}
