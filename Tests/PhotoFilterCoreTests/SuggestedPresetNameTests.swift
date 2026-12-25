import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SuggestedPresetNameTests: XCTestCase {
    func testSuggestedPresetNameUsesFilterAndIntensity() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.suggestedCustomPresetName, "내 필터")
        model.applyPreset(.sunset, intensity: 0.5)
        XCTAssertEqual(model.suggestedCustomPresetName, "노을 50%")
        model.reapplyLastPreset(intensity: 1)
        XCTAssertEqual(model.suggestedCustomPresetName, "노을")
    }
}
