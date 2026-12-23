import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalHalfRangeCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalHalfRangeTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalHalfRangeText, "비율 총합 반범위 22.44")
    }

    func testRatioTotalHalfRangeTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalHalfRangeText, "비율 총합 반범위 38.29")
    }

    func testRatioTotalHalfRangeTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalHalfRangeText, "비율 총합 반범위 38.29")
        model.redo()
        XCTAssertEqual(model.ratioTotalHalfRangeText, "비율 총합 반범위 28.15")
    }
}
