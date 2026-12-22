import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalPerimeterRatioSumCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDiagonalPerimeterRatioSumTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.diagonalPerimeterRatioSumText, "대각선 둘레 비율 합 1.84")
    }

    func testDiagonalPerimeterRatioSumTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.diagonalPerimeterRatioSumText, "대각선 둘레 비율 합 1.84")
    }

    func testDiagonalPerimeterRatioSumTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.diagonalPerimeterRatioSumText, "대각선 둘레 비율 합 1.84")
        model.redo()
        XCTAssertEqual(model.diagonalPerimeterRatioSumText, "대각선 둘레 비율 합 1.91")
    }
}
