import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterDiagonalRatioCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testPerimeterDiagonalRatioTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.perimeterDiagonalRatioText, "둘레 대 대각선 2.68:1")
    }

    func testPerimeterDiagonalRatioTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.perimeterDiagonalRatioText, "둘레 대 대각선 2.68:1")
    }

    func testPerimeterDiagonalRatioTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.perimeterDiagonalRatioText, "둘레 대 대각선 2.68:1")
        model.redo()
        XCTAssertEqual(model.perimeterDiagonalRatioText, "둘레 대 대각선 2.83:1")
    }
}
