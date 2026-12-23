import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanAbsoluteDeviationCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanAbsoluteDeviationTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanAbsoluteDeviationText, "비율 총합 평균 평균 절대 편차 9.32")
    }

    func testRatioTotalMeanAbsoluteDeviationTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanAbsoluteDeviationText, "비율 총합 평균 평균 절대 편차 16.26")
    }

    func testRatioTotalMeanAbsoluteDeviationTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanAbsoluteDeviationText, "비율 총합 평균 평균 절대 편차 16.26")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanAbsoluteDeviationText, "비율 총합 평균 평균 절대 편차 11.86")
    }
}
