import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShorterSideRatioAverageCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testShorterSideRatioAverageTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.shorterSideRatioAverageText, "짧은 변 비율 평균 0.37")
    }

    func testShorterSideRatioAverageTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.shorterSideRatioAverageText, "짧은 변 비율 평균 0.37")
    }

    func testShorterSideRatioAverageTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.shorterSideRatioAverageText, "짧은 변 비율 평균 0.37")
        model.redo()
        XCTAssertEqual(model.shorterSideRatioAverageText, "짧은 변 비율 평균 0.65")
    }
}
