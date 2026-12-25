import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalShorterRatioAccessibilityTests: XCTestCase {
    func testDiagonalShorterRatioAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.diagonalShorterRatioAccessibilityText, "사진 대각선 짧은 변 비율, 대각선 대 짧은 변 1.80:1")
    }
}
