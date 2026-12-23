import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class ShorterSideRatioSumCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testShorterSideRatioSumTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.shorterSideRatioSumText, "짧은 변 비율 합 1.11")
    }

    func testShorterSideRatioSumTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.shorterSideRatioSumText, "짧은 변 비율 합 1.11")
    }

    func testShorterSideRatioSumTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.shorterSideRatioSumText, "짧은 변 비율 합 1.11")
        model.redo()
        XCTAssertEqual(model.shorterSideRatioSumText, "짧은 변 비율 합 1.96")
    }
}
