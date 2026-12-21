import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PhotoEditorModelTests: XCTestCase {
    private func sampleImage() -> CIImage {
        CIImage(color: CIColor(red: 0.2, green: 0.4, blue: 0.6))
            .cropped(to: CGRect(x: 0, y: 0, width: 8, height: 6))
    }

    func testComparisonFractionClamps() {
        let model = PhotoEditorModel(original: sampleImage(), comparisonFraction: 2)
        XCTAssertEqual(model.comparisonFraction, 1)
        model.setComparisonFraction(-1)
        XCTAssertEqual(model.comparisonFraction, 0)
    }

    func testApplyPresetUpdatesSettingsAndEditedExtent() {
        let model = PhotoEditorModel(original: sampleImage())
        model.applyPreset(.mono)
        XCTAssertEqual(model.settings.saturation, 0)
        XCTAssertEqual(model.edited.extent, model.original.extent)
    }

    func testRenderProducesImage() {
        let model = PhotoEditorModel(original: sampleImage())
        XCTAssertEqual(model.render(model.edited)?.width, 8)
    }
}
