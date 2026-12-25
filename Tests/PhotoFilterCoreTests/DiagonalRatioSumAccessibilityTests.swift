import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalRatioSumAccessibilityTests: XCTestCase {
    func testDiagonalRatioSumAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.diagonalRatioSumAccessibilityText, "사진 대각선 비율 합, 대각선 비율 합 3.37")
    }
}
