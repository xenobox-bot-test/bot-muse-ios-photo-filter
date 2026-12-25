import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalRatioAccessibilityTests: XCTestCase {
    func testDiagonalRatioAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.diagonalRatioAccessibilityText, "사진 대각선 비율, 대각선 대 긴 변 1.20:1")
    }
}
