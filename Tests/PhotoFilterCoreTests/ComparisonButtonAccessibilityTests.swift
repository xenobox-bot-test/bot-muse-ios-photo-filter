import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonButtonAccessibilityTests: XCTestCase {
    func testComparisonAccessibilityTextTracksView() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertFalse(model.comparisonAccessibilityText.isEmpty)
        model.showOriginal()
        XCTAssertTrue(model.comparisonAccessibilityText.contains("0") || model.comparisonAccessibilityText.contains("원본"))
    }
}
