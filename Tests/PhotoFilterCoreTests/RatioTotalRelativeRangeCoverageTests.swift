import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalRelativeRangeCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalRelativeRangeTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalRelativeRangeText, "비율 총합 상대 범위 113.3%")
    }

    func testRatioTotalRelativeRangeTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalRelativeRangeText, "비율 총합 상대 범위 116.0%")
    }

    func testRatioTotalRelativeRangeTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalRelativeRangeText, "비율 총합 상대 범위 116.0%")
        model.redo()
        XCTAssertEqual(model.ratioTotalRelativeRangeText, "비율 총합 상대 범위 115.1%")
    }
}
