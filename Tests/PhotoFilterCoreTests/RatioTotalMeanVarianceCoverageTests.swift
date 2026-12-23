import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanVarianceCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanVarianceTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanVarianceText, "비율 총합 평균 분산 86.79")
    }

    func testRatioTotalMeanVarianceTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanVarianceText, "비율 총합 평균 분산 264.28")
    }

    func testRatioTotalMeanVarianceTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanVarianceText, "비율 총합 평균 분산 264.28")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanVarianceText, "비율 총합 평균 분산 140.75")
    }
}
