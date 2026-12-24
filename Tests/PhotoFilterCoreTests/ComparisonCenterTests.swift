import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonCenterTests: XCTestCase {
    func testCenterRestoresHalfComparisonAfterToggle() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 20, height: 20)))
        editor.showOriginal()
        XCTAssertEqual(editor.showComparisonCenter(), 0.5)
        XCTAssertEqual(editor.comparisonPercent, 50)
        editor.showEdited()
        XCTAssertEqual(editor.showComparisonCenter(), 0.5)
    }
}
