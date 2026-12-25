import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalAccessibilityTests: XCTestCase {
    func testDiagonalAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 4))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.diagonalAccessibilityText, "사진 대각선, 대각선 5.0")
    }
}
