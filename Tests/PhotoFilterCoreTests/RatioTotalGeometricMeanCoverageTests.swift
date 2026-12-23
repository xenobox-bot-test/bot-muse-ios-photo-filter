import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalGeometricMeanCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalGeometricMeanTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalGeometricMeanText, "비율 총합 기하 평균 32.62")
    }

    func testRatioTotalGeometricMeanTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalGeometricMeanText, "비율 총합 기하 평균 53.77")
    }

    func testRatioTotalGeometricMeanTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalGeometricMeanText, "비율 총합 기하 평균 53.77")
        model.redo()
        XCTAssertEqual(model.ratioTotalGeometricMeanText, "비율 총합 기하 평균 40.00")
    }
}
