import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMidpointCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMidpointTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMidpointText, "비율 총합 중간값 39.59")
    }

    func testRatioTotalMidpointTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMidpointText, "비율 총합 중간값 66.01")
    }

    func testRatioTotalMidpointTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMidpointText, "비율 총합 중간값 66.01")
        model.redo()
        XCTAssertEqual(model.ratioTotalMidpointText, "비율 총합 중간값 48.91")
    }
}
