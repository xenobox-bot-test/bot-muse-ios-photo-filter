import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AreaDiagonalRatioAccessibilityTests: XCTestCase {
    func testAreaDiagonalRatioAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.areaDiagonalRatioAccessibilityText, "사진 넓이 대각선 비율, 넓이 대 대각선 1.66:1")
    }
}
