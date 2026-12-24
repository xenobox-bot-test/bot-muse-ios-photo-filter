import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonResultBoundaryTests: XCTestCase {
    private func editor() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testInitialComparisonPercent() {
        XCTAssertEqual(editor().comparisonPercent, 50)
    }

    func testComparisonPercentAfterChange() {
        let editor = editor()
        editor.setComparisonFraction(0.25)
        XCTAssertEqual(editor.comparisonPercent, 25)
    }

    func testComparisonPercentClamped() {
        let editor = editor()
        editor.setComparisonFraction(2)
        XCTAssertEqual(editor.comparisonPercent, 100)
    }
}
