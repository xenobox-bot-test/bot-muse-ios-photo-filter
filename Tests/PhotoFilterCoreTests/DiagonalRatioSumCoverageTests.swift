import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalRatioSumCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDiagonalRatioSumTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.diagonalRatioSumText, "대각선 비율 합 3.73")
    }

    func testDiagonalRatioSumTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.diagonalRatioSumText, "대각선 비율 합 3.73")
    }

    func testDiagonalRatioSumTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.diagonalRatioSumText, "대각선 비율 합 3.73")
        model.redo()
        XCTAssertEqual(model.diagonalRatioSumText, "대각선 비율 합 3.18")
    }
}
