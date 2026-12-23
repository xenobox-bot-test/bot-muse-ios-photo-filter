import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AreaRatioAverageCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testAreaRatioAverageTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.areaRatioAverageText, "넓이 비율 평균 10.57")
    }

    func testAreaRatioAverageTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.areaRatioAverageText, "넓이 비율 평균 21.14")
    }

    func testAreaRatioAverageTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.areaRatioAverageText, "넓이 비율 평균 21.14")
        model.redo()
        XCTAssertEqual(model.areaRatioAverageText, "넓이 비율 평균 14.79")
    }
}
