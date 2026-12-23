import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanSquareSumCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanSquareSumTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanSquareSumText, "비율 총합 평균 제곱합 2793.19")
    }

    func testRatioTotalMeanSquareSumTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanSquareSumText, "비율 총합 평균 제곱합 7742.97")
    }

    func testRatioTotalMeanSquareSumTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanSquareSumText, "비율 총합 평균 제곱합 7742.97")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanSquareSumText, "비율 총합 평균 제곱합 4255.05")
    }
}
