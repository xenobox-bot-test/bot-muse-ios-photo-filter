import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShareAccessibilityTests: XCTestCase {
    func testShareAccessibilityIncludesSummary() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertTrue(editor.shareAccessibilityText.contains("설정 공유"))
        XCTAssertTrue(editor.shareAccessibilityText.contains(editor.settingsSummaryText))
    }
}
