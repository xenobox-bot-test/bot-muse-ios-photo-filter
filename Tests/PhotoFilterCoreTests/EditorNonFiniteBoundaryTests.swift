import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class EditorNonFiniteBoundaryTests: XCTestCase {
    private func makeModel(comparisonFraction: Double = 0.5) -> PhotoEditorModel {
        PhotoEditorModel(
            original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)),
            comparisonFraction: comparisonFraction
        )
    }

    func testNaNComparisonFractionFallsBackToHalf() {
        let model = makeModel(comparisonFraction: .nan)
        XCTAssertEqual(model.comparisonFraction, 0.5)
        model.setComparisonFraction(.nan)
        XCTAssertEqual(model.comparisonFraction, 0.5)
    }

    func testInfiniteComparisonFractionClampsToBounds() {
        let model = makeModel(comparisonFraction: .infinity)
        XCTAssertEqual(model.comparisonFraction, 1)
        model.setComparisonFraction(-.infinity)
        XCTAssertEqual(model.comparisonFraction, 0)
    }

    func testNaNCropInsetLeavesImageUncropped() {
        let model = makeModel()
        model.cropInset(fraction: .nan)
        XCTAssertEqual(model.edited.extent.width, 40)
        XCTAssertEqual(model.edited.extent.height, 20)
    }
}
