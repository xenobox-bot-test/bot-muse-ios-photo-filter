import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanHarmonicMeanCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanHarmonicMeanTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanHarmonicMeanText, "비율 총합 평균 조화 평균 33.79")
    }

    func testRatioTotalMeanHarmonicMeanTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanHarmonicMeanText, "비율 총합 평균 조화 평균 55.66")
    }

    func testRatioTotalMeanHarmonicMeanTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanHarmonicMeanText, "비율 총합 평균 조화 평균 55.66")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanHarmonicMeanText, "비율 총합 평균 조화 평균 41.42")
    }
}
