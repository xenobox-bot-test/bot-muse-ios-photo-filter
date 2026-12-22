import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalRatioCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDiagonalRatioTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.diagonalRatioText, "대각선 대 긴 변 1.12:1")
    }

    func testDiagonalRatioTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.diagonalRatioText, "대각선 대 긴 변 1.12:1")
        model.redo()
        XCTAssertEqual(model.diagonalRatioText, "대각선 대 긴 변 1.41:1")
    }

    func testDiagonalRatioTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.diagonalRatioText, "대각선 대 긴 변 1.12:1")
    }
}
