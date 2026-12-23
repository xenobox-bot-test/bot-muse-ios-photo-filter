import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalAbsoluteDeviationCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalAbsoluteDeviationTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalAbsoluteDeviationText, "비율 총합 평균 절대 편차 22.44")
    }

    func testRatioTotalAbsoluteDeviationTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalAbsoluteDeviationText, "비율 총합 평균 절대 편차 38.29")
    }

    func testRatioTotalAbsoluteDeviationTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalAbsoluteDeviationText, "비율 총합 평균 절대 편차 38.29")
        model.redo()
        XCTAssertEqual(model.ratioTotalAbsoluteDeviationText, "비율 총합 평균 절대 편차 28.15")
    }
}
