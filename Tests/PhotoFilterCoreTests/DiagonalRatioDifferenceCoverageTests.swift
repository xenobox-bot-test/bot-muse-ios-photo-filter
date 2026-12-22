import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class DiagonalRatioDifferenceCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDiagonalRatioDifferenceTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.diagonalRatioDifferenceText, "대각선 비율 차이 0.45")
    }

    func testDiagonalRatioDifferenceTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.diagonalRatioDifferenceText, "대각선 비율 차이 0.45")
    }

    func testDiagonalRatioDifferenceTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.diagonalRatioDifferenceText, "대각선 비율 차이 0.45")
        model.redo()
        XCTAssertEqual(model.diagonalRatioDifferenceText, "대각선 비율 차이 0.00")
    }
}
