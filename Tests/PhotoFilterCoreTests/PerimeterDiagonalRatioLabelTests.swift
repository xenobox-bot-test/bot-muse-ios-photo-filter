import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterDiagonalRatioLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultPerimeterDiagonalRatioText() {
        XCTAssertEqual(makeModel().perimeterDiagonalRatioText, "둘레 대 대각선 2.68:1")
    }

    func testPerimeterDiagonalRatioTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.perimeterDiagonalRatioText, "둘레 대 대각선 2.83:1")
    }

    func testPerimeterDiagonalRatioTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.perimeterDiagonalRatioText, "둘레 대 대각선 2.68:1")
    }
}
