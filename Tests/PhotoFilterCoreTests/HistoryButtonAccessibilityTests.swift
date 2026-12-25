import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class HistoryButtonAccessibilityTests: XCTestCase {
    func testHistoryAccessibilityTextTracksEdits() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertTrue(model.historyAccessibilityText.contains("없음"))
        model.rotate()
        XCTAssertTrue(model.historyAccessibilityText.contains("가능"))
    }
}
