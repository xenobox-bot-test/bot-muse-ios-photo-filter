import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalRatioSumLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultDiagonalRatioSumText() {
        XCTAssertEqual(makeModel().diagonalRatioSumText, "대각선 비율 합 3.73")
    }

    func testDiagonalRatioSumTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.diagonalRatioSumText, "대각선 비율 합 3.18")
    }

    func testDiagonalRatioSumTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.diagonalRatioSumText, "대각선 비율 합 3.73")
    }
}
