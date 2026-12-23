import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalVariationCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalVariationTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalVariationText, "비율 총합 변동 계수 56.7%")
    }

    func testRatioTotalVariationTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalVariationText, "비율 총합 변동 계수 58.0%")
    }

    func testRatioTotalVariationTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalVariationText, "비율 총합 변동 계수 58.0%")
        model.redo()
        XCTAssertEqual(model.ratioTotalVariationText, "비율 총합 변동 계수 57.6%")
    }
}
