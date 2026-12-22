import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShorterShareLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultShorterShareText() {
        XCTAssertEqual(makeModel().shorterShareText, "짧은 변 비중 33.3%")
    }

    func testShorterShareTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.shorterShareText, "짧은 변 비중 50.0%")
    }

    func testShorterShareTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.shorterShareText, "짧은 변 비중 33.3%")
    }
}
