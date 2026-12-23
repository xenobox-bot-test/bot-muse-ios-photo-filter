import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalArithmeticGeometricGapCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalArithmeticGeometricGapTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalArithmeticGeometricGapText, "비율 총합 산술 기하 차이 6.97")
    }

    func testRatioTotalArithmeticGeometricGapTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalArithmeticGeometricGapText, "비율 총합 산술 기하 차이 12.24")
    }

    func testRatioTotalArithmeticGeometricGapTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalArithmeticGeometricGapText, "비율 총합 산술 기하 차이 12.24")
        model.redo()
        XCTAssertEqual(model.ratioTotalArithmeticGeometricGapText, "비율 총합 산술 기하 차이 8.91")
    }
}
