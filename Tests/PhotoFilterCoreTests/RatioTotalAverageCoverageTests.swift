import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalAverageCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalAverageTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalAverageText, "비율 총합 평균 39.59")
    }

    func testRatioTotalAverageTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalAverageText, "비율 총합 평균 66.01")
    }

    func testRatioTotalAverageTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalAverageText, "비율 총합 평균 66.01")
        model.redo()
        XCTAssertEqual(model.ratioTotalAverageText, "비율 총합 평균 48.91")
    }
}
