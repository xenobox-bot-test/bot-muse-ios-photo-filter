import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalRatioAverageCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDiagonalRatioAverageTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.diagonalRatioAverageText, "대각선 비율 평균 1.24")
    }

    func testDiagonalRatioAverageTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.diagonalRatioAverageText, "대각선 비율 평균 1.24")
    }

    func testDiagonalRatioAverageTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.diagonalRatioAverageText, "대각선 비율 평균 1.24")
        model.redo()
        XCTAssertEqual(model.diagonalRatioAverageText, "대각선 비율 평균 1.06")
    }
}
