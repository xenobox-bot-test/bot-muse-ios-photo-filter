import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonToggleTitleTests: XCTestCase {
    func testToggleButtonShowsComparisonPercent() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.comparisonToggleButtonTitle, "비교 전환 50%")
        model.showOriginal()
        XCTAssertEqual(model.comparisonToggleButtonTitle, "비교 전환 100%")
    }
}
