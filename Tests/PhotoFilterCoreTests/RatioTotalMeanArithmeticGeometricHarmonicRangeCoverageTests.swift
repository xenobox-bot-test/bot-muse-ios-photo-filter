import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanArithmeticGeometricHarmonicRangeCoverageTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testRatioTotalMeanArithmeticGeometricHarmonicRangeTextAfterInsetCrop() {
        let model = makeModel()
        model.cropInset(fraction: 0.25)
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricHarmonicRangeText, "비율 총합 평균 산술 기하 조화 범위 33.79-36.19")
    }

    func testRatioTotalMeanArithmeticGeometricHarmonicRangeTextAfterReset() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.reset()
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricHarmonicRangeText, "비율 총합 평균 산술 기하 조화 범위 55.66-60.06")
    }

    func testRatioTotalMeanArithmeticGeometricHarmonicRangeTextAfterUndoAndRedo() {
        let model = makeModel()
        model.cropToCenterSquare()
        model.undo()
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricHarmonicRangeText, "비율 총합 평균 산술 기하 조화 범위 55.66-60.06")
        model.redo()
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricHarmonicRangeText, "비율 총합 평균 산술 기하 조화 범위 41.42-44.57")
    }
}
