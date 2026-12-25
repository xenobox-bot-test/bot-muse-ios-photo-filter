import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SuggestedPresetTitleTests: XCTestCase {
    func testButtonShowsSuggestedPresetName() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        model.applyPreset(.sunset, intensity: 0.5)
        XCTAssertEqual(model.suggestedCustomPresetButtonTitle, "이름 제안 노을 50%")
    }
}
