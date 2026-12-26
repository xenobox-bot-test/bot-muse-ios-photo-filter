import CoreImage
import XCTest
@testable import PhotoFilterCore
@MainActor final class RecommendedIntensityUITests: XCTestCase {
    func testRecommendedIntensityApply() {
        let editor = PhotoEditorModel(original: CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 4, height: 4)))
        editor.applyPreset(.oak, intensity: 1)
        editor.applyRecommendedIntensity()
        XCTAssertEqual(editor.lastAppliedIntensity, FilterPreset.oak.recommendedIntensity, accuracy: 0.001)
    }
}
