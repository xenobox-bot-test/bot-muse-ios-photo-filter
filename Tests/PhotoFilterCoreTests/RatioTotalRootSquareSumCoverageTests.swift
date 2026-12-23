import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalRootSquareSumCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalRootSquareSumTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalRootSquareSumText, "비율 총합 제곱근 제곱합 64.36")
    }

    func testRatioTotalRootSquareSumTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalRootSquareSumText, "비율 총합 제곱근 제곱합 107.93")
    }

    func testRatioTotalRootSquareSumTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalRootSquareSumText, "비율 총합 제곱근 제곱합 107.93")
        model.redo()
        XCTAssertEqual(model.ratioTotalRootSquareSumText, "비율 총합 제곱근 제곱합 79.81")
    }
}
