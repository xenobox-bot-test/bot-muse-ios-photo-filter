import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShareTextFilterTests: XCTestCase {
    func testShareTextNamesScaledFilterAndSettings() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.vivid, intensity: 0.5)
        XCTAssertTrue(model.shareText.hasPrefix("현재 필터: 선명하게 50%, 노출"))
        XCTAssertTrue(model.shareAccessibilityText.contains("선명하게 50%"))
    }
}
