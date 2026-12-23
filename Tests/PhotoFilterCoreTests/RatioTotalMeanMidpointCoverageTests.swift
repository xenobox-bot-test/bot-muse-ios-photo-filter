import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanMidpointCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanMidpointTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanMidpointText, "비율 총합 평균 중간값 36.19")
    }

    func testRatioTotalMeanMidpointTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanMidpointText, "비율 총합 평균 중간값 60.06")
    }

    func testRatioTotalMeanMidpointTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanMidpointText, "비율 총합 평균 중간값 60.06")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanMidpointText, "비율 총합 평균 중간값 44.57")
    }
}
