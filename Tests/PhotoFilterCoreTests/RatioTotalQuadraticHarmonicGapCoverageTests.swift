import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalQuadraticHarmonicGapCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalQuadraticHarmonicGapTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalQuadraticHarmonicGapText, "비율 총합 이차 조화 차이 18.63")
    }

    func testRatioTotalQuadraticHarmonicGapTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalQuadraticHarmonicGapText, "비율 총합 이차 조화 차이 32.51")
    }

    func testRatioTotalQuadraticHarmonicGapTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalQuadraticHarmonicGapText, "비율 총합 이차 조화 차이 32.51")
        model.redo()
        XCTAssertEqual(model.ratioTotalQuadraticHarmonicGapText, "비율 총합 이차 조화 차이 23.73")
    }
}
