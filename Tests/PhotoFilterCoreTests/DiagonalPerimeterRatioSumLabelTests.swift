import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalPerimeterRatioSumLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultDiagonalPerimeterRatioSumText() {
        XCTAssertEqual(makeModel().diagonalPerimeterRatioSumText, "대각선 둘레 비율 합 1.84")
    }

    func testDiagonalPerimeterRatioSumTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.diagonalPerimeterRatioSumText, "대각선 둘레 비율 합 1.91")
    }

    func testDiagonalPerimeterRatioSumTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.diagonalPerimeterRatioSumText, "대각선 둘레 비율 합 1.84")
    }
}
