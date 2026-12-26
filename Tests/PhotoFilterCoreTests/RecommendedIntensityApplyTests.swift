import CoreImage
import XCTest
@testable import PhotoFilterCore
@MainActor final class RecommendedIntensityApplyTests: XCTestCase {
    func testApplyRecommendedIntensityUsesCategoryValue() {
        let editor = PhotoEditorModel(original: CIImage(color: CIColor(red: 0.2, green: 0.4, blue: 0.6)).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 6)))
        editor.applyPreset(.oak, intensity: 1)
        editor.applyRecommendedIntensity()
        XCTAssertEqual(editor.lastAppliedIntensity, 0.75, accuracy: 0.001)
    }
}
