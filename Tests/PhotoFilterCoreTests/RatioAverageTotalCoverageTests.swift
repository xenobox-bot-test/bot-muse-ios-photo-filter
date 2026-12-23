import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioAverageTotalCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioAverageTotalTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioAverageTotalText, "비율 평균 총합 17.15")
    }

    func testRatioAverageTotalTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioAverageTotalText, "비율 평균 총합 27.72")
    }

    func testRatioAverageTotalTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioAverageTotalText, "비율 평균 총합 27.72")
        model.redo()
        XCTAssertEqual(model.ratioAverageTotalText, "비율 평균 총합 20.76")
    }
}
