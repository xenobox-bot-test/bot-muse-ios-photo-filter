import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class HistoryAccessibilityTests: XCTestCase {
    func testHistoryAccessibilityText() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 1, height: 1))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.historyAccessibilityText, "편집 기록, 편집 기록 없음")
    }
}
