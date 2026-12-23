import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanQuadraticArithmeticGapCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanQuadraticArithmeticGapTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanQuadraticArithmeticGapText, "비율 총합 평균 이차 산술 차이 1.18")
    }

    func testRatioTotalMeanQuadraticArithmeticGapTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanQuadraticArithmeticGapText, "비율 총합 평균 이차 산술 차이 2.16")
    }

    func testRatioTotalMeanQuadraticArithmeticGapTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanQuadraticArithmeticGapText, "비율 총합 평균 이차 산술 차이 2.16")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanQuadraticArithmeticGapText, "비율 총합 평균 이차 산술 차이 1.55")
    }
}
