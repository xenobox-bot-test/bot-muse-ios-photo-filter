import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalRatioAverageLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultDiagonalRatioAverageText() {
        XCTAssertEqual(makeModel().diagonalRatioAverageText, "대각선 비율 평균 1.24")
    }

    func testDiagonalRatioAverageTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.diagonalRatioAverageText, "대각선 비율 평균 1.06")
    }

    func testDiagonalRatioAverageTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.diagonalRatioAverageText, "대각선 비율 평균 1.24")
    }
}
