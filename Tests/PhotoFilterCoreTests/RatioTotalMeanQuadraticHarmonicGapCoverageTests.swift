import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanQuadraticHarmonicGapCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanQuadraticHarmonicGapTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanQuadraticHarmonicGapText, "비율 총합 평균 이차 조화 차이 3.58")
    }

    func testRatioTotalMeanQuadraticHarmonicGapTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanQuadraticHarmonicGapText, "비율 총합 평균 이차 조화 차이 6.56")
    }

    func testRatioTotalMeanQuadraticHarmonicGapTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanQuadraticHarmonicGapText, "비율 총합 평균 이차 조화 차이 6.56")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanQuadraticHarmonicGapText, "비율 총합 평균 이차 조화 차이 4.71")
    }
}
