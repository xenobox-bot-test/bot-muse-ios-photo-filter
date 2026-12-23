import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterRatioSumCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testPerimeterRatioSumTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.perimeterRatioSumText, "둘레 비율 합 11.68")
    }

    func testPerimeterRatioSumTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.perimeterRatioSumText, "둘레 비율 합 11.68")
    }

    func testPerimeterRatioSumTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.perimeterRatioSumText, "둘레 비율 합 11.68")
        model.redo()
        XCTAssertEqual(model.perimeterRatioSumText, "둘레 비율 합 10.83")
    }
}
