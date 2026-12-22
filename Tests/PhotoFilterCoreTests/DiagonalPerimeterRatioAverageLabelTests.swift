import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalPerimeterRatioAverageLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultDiagonalPerimeterRatioAverageText() {
        XCTAssertEqual(makeModel().diagonalPerimeterRatioAverageText, "대각선 둘레 비율 평균 0.92")
    }

    func testDiagonalPerimeterRatioAverageTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.diagonalPerimeterRatioAverageText, "대각선 둘레 비율 평균 0.96")
    }

    func testDiagonalPerimeterRatioAverageTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.diagonalPerimeterRatioAverageText, "대각선 둘레 비율 평균 0.92")
    }
}
