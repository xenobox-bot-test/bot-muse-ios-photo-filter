import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonButtonsTests: XCTestCase {
    func testOriginalAndEditedButtons() {
        let editor = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(editor.showOriginal(), 1)
        XCTAssertEqual(editor.showEdited(), 0)
        XCTAssertEqual(editor.showComparisonCenter(), 0.5)
    }
}
