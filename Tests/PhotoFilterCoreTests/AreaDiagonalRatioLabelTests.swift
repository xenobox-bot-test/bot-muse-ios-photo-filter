import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AreaDiagonalRatioLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultAreaDiagonalRatioText() {
        XCTAssertEqual(makeModel().areaDiagonalRatioText, "넓이 대 대각선 17.89:1")
    }

    func testAreaDiagonalRatioTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.areaDiagonalRatioText, "넓이 대 대각선 14.14:1")
    }

    func testAreaDiagonalRatioTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.areaDiagonalRatioText, "넓이 대 대각선 17.89:1")
    }
}
