import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class AreaRatioSumCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testAreaRatioSumTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.areaRatioSumText, "넓이 비율 합 42.28")
    }

    func testAreaRatioSumTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.areaRatioSumText, "넓이 비율 합 84.56")
    }

    func testAreaRatioSumTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.areaRatioSumText, "넓이 비율 합 84.56")
        model.redo()
        XCTAssertEqual(model.areaRatioSumText, "넓이 비율 합 59.14")
    }
}
