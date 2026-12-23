import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanRootSquareSumCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanRootSquareSumTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanRootSquareSumText, "비율 총합 평균 제곱근 제곱합 52.85")
    }

    func testRatioTotalMeanRootSquareSumTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanRootSquareSumText, "비율 총합 평균 제곱근 제곱합 87.99")
    }

    func testRatioTotalMeanRootSquareSumTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanRootSquareSumText, "비율 총합 평균 제곱근 제곱합 87.99")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanRootSquareSumText, "비율 총합 평균 제곱근 제곱합 65.23")
    }
}
