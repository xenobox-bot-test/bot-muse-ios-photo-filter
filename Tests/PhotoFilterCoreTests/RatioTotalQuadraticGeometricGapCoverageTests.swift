import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalQuadraticGeometricGapCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalQuadraticGeometricGapTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalQuadraticGeometricGapText, "비율 총합 이차 기하 차이 12.89")
    }

    func testRatioTotalQuadraticGeometricGapTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalQuadraticGeometricGapText, "비율 총합 이차 기하 차이 22.54")
    }

    func testRatioTotalQuadraticGeometricGapTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalQuadraticGeometricGapText, "비율 총합 이차 기하 차이 22.54")
        model.redo()
        XCTAssertEqual(model.ratioTotalQuadraticGeometricGapText, "비율 총합 이차 기하 차이 16.44")
    }
}
