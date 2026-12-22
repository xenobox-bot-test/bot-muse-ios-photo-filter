import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalRatioLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultDiagonalRatioText() {
        XCTAssertEqual(makeModel().diagonalRatioText, "대각선 대 긴 변 1.12:1")
    }

    func testDiagonalRatioTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.diagonalRatioText, "대각선 대 긴 변 1.41:1")
    }

    func testDiagonalRatioTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.diagonalRatioText, "대각선 대 긴 변 1.12:1")
    }
}
