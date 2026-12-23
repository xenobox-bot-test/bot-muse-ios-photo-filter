import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanArithmeticGeometricGapCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanArithmeticGeometricGapTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricGapText, "비율 총합 평균 산술 기하 차이 1.22")
    }

    func testRatioTotalMeanArithmeticGeometricGapTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricGapText, "비율 총합 평균 산술 기하 차이 2.24")
    }

    func testRatioTotalMeanArithmeticGeometricGapTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricGapText, "비율 총합 평균 산술 기하 차이 2.24")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricGapText, "비율 총합 평균 산술 기하 차이 1.61")
    }
}
