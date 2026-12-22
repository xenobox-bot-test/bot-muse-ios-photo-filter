import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LongSideRatioAverageCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testLongSideRatioAverageTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.longSideRatioAverageText, "긴 변 비율 평균 1.08")
    }

    func testLongSideRatioAverageTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.longSideRatioAverageText, "긴 변 비율 평균 1.08")
    }

    func testLongSideRatioAverageTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.longSideRatioAverageText, "긴 변 비율 평균 1.08")
        model.redo()
        XCTAssertEqual(model.longSideRatioAverageText, "긴 변 비율 평균 0.65")
    }
}
