import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanGeometricMeanCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanGeometricMeanTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanGeometricMeanText, "비율 총합 평균 기하 평균 34.97")
    }

    func testRatioTotalMeanGeometricMeanTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanGeometricMeanText, "비율 총합 평균 기하 평균 57.82")
    }

    func testRatioTotalMeanGeometricMeanTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanGeometricMeanText, "비율 총합 평균 기하 평균 57.82")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanGeometricMeanText, "비율 총합 평균 기하 평균 42.97")
    }
}
