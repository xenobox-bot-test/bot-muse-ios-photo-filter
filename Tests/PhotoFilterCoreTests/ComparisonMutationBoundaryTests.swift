import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonMutationBoundaryTests: XCTestCase {
    private func model() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testComparisonMutationIsClamped() {
        let model = model()
        model.setComparisonFraction(2)
        XCTAssertEqual(model.comparisonFraction, 1)
        model.setComparisonFraction(-1)
        XCTAssertEqual(model.comparisonFraction, 0)
    }

    func testComparisonNaNFallsBack() {
        let model = model()
        model.setComparisonFraction(.nan)
        XCTAssertEqual(model.comparisonFraction, 0.5)
    }

    func testComparisonInfinityClamps() {
        let model = model()
        model.setComparisonFraction(.infinity)
        XCTAssertEqual(model.comparisonFraction, 1)
    }
}
