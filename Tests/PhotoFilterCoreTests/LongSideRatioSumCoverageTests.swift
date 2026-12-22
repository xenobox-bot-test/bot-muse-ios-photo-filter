import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LongSideRatioSumCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testLongSideRatioSumTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.longSideRatioSumText, "긴 변 비율 합 3.23")
    }

    func testLongSideRatioSumTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.longSideRatioSumText, "긴 변 비율 합 3.23")
    }

    func testLongSideRatioSumTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.longSideRatioSumText, "긴 변 비율 합 3.23")
        model.redo()
        XCTAssertEqual(model.longSideRatioSumText, "긴 변 비율 합 1.96")
    }
}
