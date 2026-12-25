import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ComparisonButtonTitleTests: XCTestCase {
    func testComparisonButtonsMarkCurrentSide() {
        let model = PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 8, height: 4)))
        XCTAssertEqual(model.originalButtonTitle, "원본 보기")
        XCTAssertEqual(model.editedButtonTitle, "편집본 보기")
        model.showOriginal()
        XCTAssertEqual(model.originalButtonTitle, "✓ 원본 보기")
        XCTAssertEqual(model.editedButtonTitle, "편집본 보기")
        model.showEdited()
        XCTAssertEqual(model.originalButtonTitle, "원본 보기")
        XCTAssertEqual(model.editedButtonTitle, "✓ 편집본 보기")
        model.showComparisonCenter()
        XCTAssertEqual(model.originalButtonTitle, "원본 보기")
        XCTAssertEqual(model.editedButtonTitle, "편집본 보기")
    }
}
