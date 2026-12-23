import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalQuadraticArithmeticGapCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalQuadraticArithmeticGapTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalQuadraticArithmeticGapText, "비율 총합 이차 산술 차이 5.92")
    }

    func testRatioTotalQuadraticArithmeticGapTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalQuadraticArithmeticGapText, "비율 총합 이차 산술 차이 10.30")
    }

    func testRatioTotalQuadraticArithmeticGapTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalQuadraticArithmeticGapText, "비율 총합 이차 산술 차이 10.30")
        model.redo()
        XCTAssertEqual(model.ratioTotalQuadraticArithmeticGapText, "비율 총합 이차 산술 차이 7.52")
    }
}
