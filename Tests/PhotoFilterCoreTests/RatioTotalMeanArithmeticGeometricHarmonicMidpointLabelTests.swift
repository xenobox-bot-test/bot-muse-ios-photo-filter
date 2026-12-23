import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanArithmeticGeometricHarmonicMidpointLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanArithmeticGeometricHarmonicMidpointText() {
        XCTAssertEqual(makeModel().ratioTotalMeanArithmeticGeometricHarmonicMidpointText, "비율 총합 평균 산술 기하 조화 중간값 57.86")
    }

    func testRatioTotalMeanArithmeticGeometricHarmonicMidpointTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricHarmonicMidpointText, "비율 총합 평균 산술 기하 조화 중간값 42.990")
    }

    func testRatioTotalMeanArithmeticGeometricHarmonicMidpointTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricHarmonicMidpointText, "비율 총합 평균 산술 기하 조화 중간값 57.86")
    }
}
