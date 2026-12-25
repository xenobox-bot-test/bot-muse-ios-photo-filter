import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SettingsResetTitleTests: XCTestCase {
    func testResetButtonShowsSettingsWhenEdited() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.settingsResetButtonTitle, "슬라이더 초기화")
        model.applyPreset(.vivid)
        XCTAssertTrue(model.settingsResetButtonTitle.hasPrefix("슬라이더 초기화 노출"))
        model.resetSettings()
        XCTAssertEqual(model.settingsResetButtonTitle, "슬라이더 초기화")
    }
}
