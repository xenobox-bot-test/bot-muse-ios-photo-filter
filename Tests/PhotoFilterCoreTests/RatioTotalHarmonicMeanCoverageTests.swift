import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalHarmonicMeanCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalHarmonicMeanTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalHarmonicMeanText, "비율 총합 조화 평균 26.87")
    }

    func testRatioTotalHarmonicMeanTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalHarmonicMeanText, "비율 총합 조화 평균 43.80")
    }

    func testRatioTotalHarmonicMeanTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalHarmonicMeanText, "비율 총합 조화 평균 43.80")
        model.redo()
        XCTAssertEqual(model.ratioTotalHarmonicMeanText, "비율 총합 조화 평균 32.71")
    }
}
