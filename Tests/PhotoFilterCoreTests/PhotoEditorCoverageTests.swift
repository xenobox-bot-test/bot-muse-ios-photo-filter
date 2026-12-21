import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoEditorCoverageTests: XCTestCase {
    private func sampleImage() -> CIImage {
        CIImage(color: CIColor(red: 0.3, green: 0.3, blue: 0.3))
            .cropped(to: CGRect(x: 0, y: 0, width: 10, height: 5))
    }

    func testWarmPresetRaisesExposure() {
        let model = PhotoEditorModel(original: sampleImage())
        model.applyPreset(.warm)
        XCTAssertGreaterThan(model.settings.exposure, 0)
        XCTAssertEqual(model.render(model.original)?.height, 5)
    }

    func testComparisonFractionAcceptsMidpoint() {
        let model = PhotoEditorModel(original: sampleImage(), comparisonFraction: 0.25)
        XCTAssertEqual(model.comparisonFraction, 0.25, accuracy: 0.0001)
        model.setComparisonFraction(0.75)
        XCTAssertEqual(model.comparisonFraction, 0.75, accuracy: 0.0001)
    }
}
