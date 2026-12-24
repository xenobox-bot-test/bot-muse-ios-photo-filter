import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testComparisonReportsValue() {
        XCTAssertEqual(editor().setComparisonFraction(0.25), 0.25)
    }

    func testComparisonReportsClamp() {
        XCTAssertEqual(editor().setComparisonFraction(2), 1)
    }

    func testComparisonReportsFallback() {
        XCTAssertEqual(editor().setComparisonFraction(.nan), 0.5)
    }
}
