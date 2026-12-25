import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonStepTests: XCTestCase {
    func testStepComparisonFractionClampsAndIgnoresNonFinite() {
        let image = CIImage(color: .white).cropped(to: CGRect(x: 0, y: 0, width: 3, height: 2))
        let model = PhotoEditorModel(original: image, comparisonFraction: 0.95)
        XCTAssertEqual(model.stepComparisonFraction(by: 0.1), 1)
        XCTAssertEqual(model.stepComparisonFraction(by: -0.25), 0.75)
        XCTAssertEqual(model.stepComparisonFraction(by: .nan), 0.75)
        XCTAssertEqual(model.stepComparisonFraction(by: .infinity), 0.75)
        XCTAssertEqual(model.stepComparisonFraction(by: -1), 0)
    }
}
