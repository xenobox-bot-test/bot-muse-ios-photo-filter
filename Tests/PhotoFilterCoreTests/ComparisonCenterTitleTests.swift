import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonCenterTitleTests: XCTestCase {
    func testComparisonCenterButtonMarksCenterState() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.comparisonCenterButtonTitle, "✓ 반반 비교")
        model.showOriginal()
        XCTAssertEqual(model.comparisonCenterButtonTitle, "반반 비교")
        model.showComparisonCenter()
        XCTAssertEqual(model.comparisonCenterButtonTitle, "✓ 반반 비교")
    }
}
