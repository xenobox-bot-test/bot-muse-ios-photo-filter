import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShorterSidePerimeterRatioLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultShorterSidePerimeterRatioText() {
        XCTAssertEqual(makeModel().shorterSidePerimeterRatioText, "짧은 변 대 둘레 0.17:1")
    }

    func testShorterSidePerimeterRatioTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.shorterSidePerimeterRatioText, "짧은 변 대 둘레 0.25:1")
    }

    func testShorterSidePerimeterRatioTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.shorterSidePerimeterRatioText, "짧은 변 대 둘레 0.17:1")
    }
}
