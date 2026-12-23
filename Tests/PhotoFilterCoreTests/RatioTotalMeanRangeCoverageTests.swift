import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanRangeCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanRangeTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanRangeText, "비율 총합 평균 범위 26.87-45.51")
    }

    func testRatioTotalMeanRangeTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanRangeText, "비율 총합 평균 범위 43.80-76.32")
    }

    func testRatioTotalMeanRangeTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanRangeText, "비율 총합 평균 범위 43.80-76.32")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanRangeText, "비율 총합 평균 범위 32.71-56.44")
    }
}
