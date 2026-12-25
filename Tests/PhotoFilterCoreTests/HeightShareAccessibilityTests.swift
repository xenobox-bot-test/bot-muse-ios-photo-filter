import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class HeightShareAccessibilityTests: XCTestCase {
    func testHeightShareAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.heightShareAccessibilityText, "사진 세로 비중, 세로 비중 40.0%")
    }
}
