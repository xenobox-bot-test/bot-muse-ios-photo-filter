import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalRangeCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalRangeTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalRangeText, "비율 총합 범위 17.15-62.03")
    }

    func testRatioTotalRangeTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalRangeText, "비율 총합 범위 27.72-104.31")
    }

    func testRatioTotalRangeTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalRangeText, "비율 총합 범위 27.72-104.31")
        model.redo()
        XCTAssertEqual(model.ratioTotalRangeText, "비율 총합 범위 20.76-77.07")
    }
}
