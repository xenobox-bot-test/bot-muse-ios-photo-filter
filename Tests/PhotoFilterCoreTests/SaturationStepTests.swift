import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class SaturationStepTests: XCTestCase {
    func testStepSaturationClampsAndIgnoresNonFinite() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.stepSaturation(by: 0.2), 1.2, accuracy: 0.0001)
        XCTAssertEqual(model.stepSaturation(by: 1), 2)
        XCTAssertEqual(model.stepSaturation(by: .nan), 2)
        XCTAssertEqual(model.stepSaturation(by: .infinity), 2)
        XCTAssertEqual(model.stepSaturation(by: -3), 0)
    }
}
