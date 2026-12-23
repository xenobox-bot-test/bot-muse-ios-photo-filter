import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanRelativeRangeCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanRelativeRangeTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanRelativeRangeText, "비율 총합 평균 상대 범위 51.5%")
    }

    func testRatioTotalMeanRelativeRangeTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanRelativeRangeText, "비율 총합 평균 상대 범위 54.1%")
    }

    func testRatioTotalMeanRelativeRangeTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanRelativeRangeText, "비율 총합 평균 상대 범위 54.1%")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanRelativeRangeText, "비율 총합 평균 상대 범위 53.2%")
    }
}
