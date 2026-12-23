import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanArithmeticHarmonicGapCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanArithmeticHarmonicGapTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanArithmeticHarmonicGapText, "비율 총합 평균 산술 조화 차이 2.40")
    }

    func testRatioTotalMeanArithmeticHarmonicGapTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanArithmeticHarmonicGapText, "비율 총합 평균 산술 조화 차이 4.40")
    }

    func testRatioTotalMeanArithmeticHarmonicGapTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanArithmeticHarmonicGapText, "비율 총합 평균 산술 조화 차이 4.40")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanArithmeticHarmonicGapText, "비율 총합 평균 산술 조화 차이 3.16")
    }
}
