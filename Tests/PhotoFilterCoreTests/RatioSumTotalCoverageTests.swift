import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioSumTotalCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioSumTotalTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioSumTotalText, "비율 합 총합 62.03")
    }

    func testRatioSumTotalTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioSumTotalText, "비율 합 총합 104.31")
    }

    func testRatioSumTotalTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioSumTotalText, "비율 합 총합 104.31")
        model.redo()
        XCTAssertEqual(model.ratioSumTotalText, "비율 합 총합 77.07")
    }
}
