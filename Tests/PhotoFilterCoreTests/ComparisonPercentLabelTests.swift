import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonPercentLabelTests: XCTestCase {
    func testDefaultComparisonPercentText() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 10, height: 10)))
        XCTAssertEqual(model.comparisonPercentText, "50%")
    }

    func testComparisonPercentTextRounds() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 10, height: 10)))
        model.setComparisonFraction(0.246)
        XCTAssertEqual(model.comparisonPercentText, "25%")
    }

    func testComparisonPercentTextClamps() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 10, height: 10)))
        model.setComparisonFraction(2)
        XCTAssertEqual(model.comparisonPercentText, "100%")
        model.setComparisonFraction(-1)
        XCTAssertEqual(model.comparisonPercentText, "0%")
    }
}
