import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalDifferenceCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalDifferenceTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalDifferenceText, "비율 총합 차이 44.88")
    }

    func testRatioTotalDifferenceTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalDifferenceText, "비율 총합 차이 76.58")
    }

    func testRatioTotalDifferenceTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalDifferenceText, "비율 총합 차이 76.58")
        model.redo()
        XCTAssertEqual(model.ratioTotalDifferenceText, "비율 총합 차이 56.31")
    }
}
