import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalArithmeticHarmonicGapCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalArithmeticHarmonicGapTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalArithmeticHarmonicGapText, "비율 총합 산술 조화 차이 12.72")
    }

    func testRatioTotalArithmeticHarmonicGapTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalArithmeticHarmonicGapText, "비율 총합 산술 조화 차이 22.21")
    }

    func testRatioTotalArithmeticHarmonicGapTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalArithmeticHarmonicGapText, "비율 총합 산술 조화 차이 22.21")
        model.redo()
        XCTAssertEqual(model.ratioTotalArithmeticHarmonicGapText, "비율 총합 산술 조화 차이 16.20")
    }
}
