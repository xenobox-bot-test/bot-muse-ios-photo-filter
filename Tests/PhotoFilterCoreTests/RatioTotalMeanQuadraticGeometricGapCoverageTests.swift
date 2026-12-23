import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanQuadraticGeometricGapCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanQuadraticGeometricGapTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanQuadraticGeometricGapText, "비율 총합 평균 이차 기하 차이 2.40")
    }

    func testRatioTotalMeanQuadraticGeometricGapTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanQuadraticGeometricGapText, "비율 총합 평균 이차 기하 차이 4.40")
    }

    func testRatioTotalMeanQuadraticGeometricGapTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanQuadraticGeometricGapText, "비율 총합 평균 이차 기하 차이 4.40")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanQuadraticGeometricGapText, "비율 총합 평균 이차 기하 차이 3.16")
    }
}
