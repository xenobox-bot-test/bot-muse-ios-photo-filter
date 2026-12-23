import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalSquareSumCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalSquareSumTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalSquareSumText, "비율 총합 제곱합 4141.87")
    }

    func testRatioTotalSquareSumTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalSquareSumText, "비율 총합 제곱합 11648.48")
    }

    func testRatioTotalSquareSumTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalSquareSumText, "비율 총합 제곱합 11648.48")
        model.redo()
        XCTAssertEqual(model.ratioTotalSquareSumText, "비율 총합 제곱합 6370.28")
    }
}
