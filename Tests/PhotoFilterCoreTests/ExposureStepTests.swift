import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ExposureStepTests: XCTestCase {
    func testStepExposureClampsAndIgnoresNonFinite() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.stepExposure(by: 0.2), 0.2, accuracy: 0.0001)
        XCTAssertEqual(model.stepExposure(by: 2), 2)
        XCTAssertEqual(model.stepExposure(by: .nan), 2)
        XCTAssertEqual(model.stepExposure(by: .infinity), 2)
        XCTAssertEqual(model.stepExposure(by: -5), -2)
    }
}
