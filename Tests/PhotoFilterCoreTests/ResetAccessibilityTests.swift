import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ResetAccessibilityTests: XCTestCase {
    func testResetAccessibilityTextTracksEdits() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.resetAccessibilityText, "초기화, 이미 기본 상태예요")
        model.rotate()
        XCTAssertEqual(model.resetAccessibilityText, "초기화, 편집 내용이 있어요")
    }
}
