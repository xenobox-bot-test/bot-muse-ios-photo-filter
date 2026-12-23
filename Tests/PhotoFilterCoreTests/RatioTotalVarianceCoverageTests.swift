import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalVarianceCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalVarianceTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalVarianceText, "비율 총합 분산 503.46")
    }

    func testRatioTotalVarianceTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalVarianceText, "비율 총합 분산 1466.29")
    }

    func testRatioTotalVarianceTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalVarianceText, "비율 총합 분산 1466.29")
        model.redo()
        XCTAssertEqual(model.ratioTotalVarianceText, "비율 총합 분산 792.60")
    }
}
