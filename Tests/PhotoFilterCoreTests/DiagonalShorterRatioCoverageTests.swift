import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalShorterRatioCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDiagonalShorterRatioTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.diagonalShorterRatioText, "대각선 대 짧은 변 2.24:1")
    }

    func testDiagonalShorterRatioTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.diagonalShorterRatioText, "대각선 대 짧은 변 2.24:1")
        model.redo()
        XCTAssertEqual(model.diagonalShorterRatioText, "대각선 대 짧은 변 1.41:1")
    }

    func testDiagonalShorterRatioTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.diagonalShorterRatioText, "대각선 대 짧은 변 2.24:1")
    }
}
