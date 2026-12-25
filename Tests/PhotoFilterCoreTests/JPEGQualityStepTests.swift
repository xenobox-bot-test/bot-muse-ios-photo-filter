import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class JPEGQualityStepTests: XCTestCase {
    func testStepJPEGQualityClampsAndIgnoresNonFinite() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.stepJPEGQuality(by: 0.2), 1)
        XCTAssertEqual(model.stepJPEGQuality(by: -0.25), 0.75)
        XCTAssertEqual(model.stepJPEGQuality(by: .nan), 0.75)
        XCTAssertEqual(model.stepJPEGQuality(by: .infinity), 0.75)
        XCTAssertEqual(model.stepJPEGQuality(by: -1), 0.1)
    }
}
