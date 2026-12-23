import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class PerimeterRatioAverageCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testPerimeterRatioAverageTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.perimeterRatioAverageText, "둘레 비율 평균 3.89")
    }

    func testPerimeterRatioAverageTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.perimeterRatioAverageText, "둘레 비율 평균 3.89")
    }

    func testPerimeterRatioAverageTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.perimeterRatioAverageText, "둘레 비율 평균 3.89")
        model.redo()
        XCTAssertEqual(model.perimeterRatioAverageText, "둘레 비율 평균 3.61")
    }
}
