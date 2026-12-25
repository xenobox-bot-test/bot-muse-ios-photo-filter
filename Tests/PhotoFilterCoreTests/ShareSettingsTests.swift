import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShareSettingsTests: XCTestCase {
    func testSettingsSummaryIsShareableText() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 8)))
        editor.applyPreset(.vivid)
        XCTAssertFalse(editor.settingsSummaryText.isEmpty)
        XCTAssertLessThanOrEqual(editor.settingsSummaryText.count, 120)
    }
}
