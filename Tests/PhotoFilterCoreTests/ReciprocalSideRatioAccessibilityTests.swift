import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ReciprocalSideRatioAccessibilityTests: XCTestCase {
    func testReciprocalSideRatioAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.reciprocalSideRatioAccessibilityText, "사진 역변 비율, 짧은 변 대 긴 변 0.67:1")
    }
}
