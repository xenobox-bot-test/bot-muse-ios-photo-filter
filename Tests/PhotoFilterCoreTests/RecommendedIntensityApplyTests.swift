import XCTest
@testable import PhotoFilterCore
@MainActor final class RecommendedIntensityApplyTests: XCTestCase {
    func testApplyRecommendedIntensityUsesCategoryValue() {
        let editor = PhotoEditorModel(original: FilterSettings())
        editor.applyPreset(.oak, intensity: 1)
        editor.applyRecommendedIntensity()
        XCTAssertEqual(editor.lastAppliedIntensity, 0.75, accuracy: 0.001)
    }
}
