import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalPerimeterRatioAverageCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDiagonalPerimeterRatioAverageTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.diagonalPerimeterRatioAverageText, "대각선 둘레 비율 평균 0.92")
    }

    func testDiagonalPerimeterRatioAverageTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.diagonalPerimeterRatioAverageText, "대각선 둘레 비율 평균 0.92")
    }

    func testDiagonalPerimeterRatioAverageTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.diagonalPerimeterRatioAverageText, "대각선 둘레 비율 평균 0.92")
        model.redo()
        XCTAssertEqual(model.diagonalPerimeterRatioAverageText, "대각선 둘레 비율 평균 0.96")
    }
}
