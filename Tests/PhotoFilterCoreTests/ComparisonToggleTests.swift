import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonToggleTests: XCTestCase {
    func testComparisonButtonsMoveBetweenOriginalAndEdited() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 20, height: 20)))
        XCTAssertEqual(editor.showOriginal(), 1)
        XCTAssertEqual(editor.toggleComparison(), 0)
        XCTAssertEqual(editor.toggleComparison(), 1)
        XCTAssertEqual(editor.showEdited(), 0)
        editor.setComparisonFraction(0.25)
        XCTAssertEqual(editor.toggleComparison(), 1)
    }
}
