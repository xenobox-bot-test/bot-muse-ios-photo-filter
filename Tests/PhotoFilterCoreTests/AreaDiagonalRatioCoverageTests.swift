import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AreaDiagonalRatioCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testAreaDiagonalRatioTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.areaDiagonalRatioText, "넓이 대 대각선 8.94:1")
    }

    func testAreaDiagonalRatioTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.areaDiagonalRatioText, "넓이 대 대각선 17.89:1")
    }

    func testAreaDiagonalRatioTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.areaDiagonalRatioText, "넓이 대 대각선 17.89:1")
        model.redo()
        XCTAssertEqual(model.areaDiagonalRatioText, "넓이 대 대각선 14.14:1")
    }
}
