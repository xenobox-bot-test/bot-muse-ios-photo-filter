import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanHalfRangeCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanHalfRangeTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanHalfRangeText, "비율 총합 평균 반범위 9.32")
    }

    func testRatioTotalMeanHalfRangeTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanHalfRangeText, "비율 총합 평균 반범위 16.26")
    }

    func testRatioTotalMeanHalfRangeTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanHalfRangeText, "비율 총합 평균 반범위 16.26")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanHalfRangeText, "비율 총합 평균 반범위 11.86")
    }
}
