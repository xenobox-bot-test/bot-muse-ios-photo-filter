import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanDeviationCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanDeviationTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanDeviationText, "비율 총합 평균 표준편차 9.32")
    }

    func testRatioTotalMeanDeviationTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanDeviationText, "비율 총합 평균 표준편차 16.26")
    }

    func testRatioTotalMeanDeviationTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanDeviationText, "비율 총합 평균 표준편차 16.26")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanDeviationText, "비율 총합 평균 표준편차 11.86")
    }
}
