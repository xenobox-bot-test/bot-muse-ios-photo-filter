import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanArithmeticGeometricHarmonicRangeLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanArithmeticGeometricHarmonicRangeText() {
        XCTAssertEqual(makeModel().ratioTotalMeanArithmeticGeometricHarmonicRangeText, "비율 총합 평균 산술 기하 조화 범위 55.66-60.06")
    }

    func testRatioTotalMeanArithmeticGeometricHarmonicRangeTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricHarmonicRangeText, "비율 총합 평균 산술 기하 조화 범위 41.42-44.57")
    }

    func testRatioTotalMeanArithmeticGeometricHarmonicRangeTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricHarmonicRangeText, "비율 총합 평균 산술 기하 조화 범위 55.66-60.06")
    }
}
