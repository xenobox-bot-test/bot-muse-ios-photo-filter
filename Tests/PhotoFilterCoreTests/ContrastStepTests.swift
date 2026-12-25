import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ContrastStepTests: XCTestCase {
    func testStepContrastClampsAndIgnoresNonFinite() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image)
        XCTAssertEqual(model.stepContrast(by: 0.1), 1.1, accuracy: 0.0001)
        XCTAssertEqual(model.stepContrast(by: 1), 1.5)
        XCTAssertEqual(model.stepContrast(by: .nan), 1.5)
        XCTAssertEqual(model.stepContrast(by: .infinity), 1.5)
        XCTAssertEqual(model.stepContrast(by: -2), 0.5)
    }
}
