import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanVariationCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanVariationTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanVariationText, "비율 총합 평균 변동 계수 25.7%")
    }

    func testRatioTotalMeanVariationTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanVariationText, "비율 총합 평균 변동 계수 27.1%")
    }

    func testRatioTotalMeanVariationTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanVariationText, "비율 총합 평균 변동 계수 27.1%")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanVariationText, "비율 총합 평균 변동 계수 26.6%")
    }
}
