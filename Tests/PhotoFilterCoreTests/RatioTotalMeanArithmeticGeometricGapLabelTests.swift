import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanArithmeticGeometricGapLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanArithmeticGeometricGapText() {
        XCTAssertEqual(makeModel().ratioTotalMeanArithmeticGeometricGapText, "비율 총합 평균 산술 기하 차이 2.24")
    }

    func testRatioTotalMeanArithmeticGeometricGapTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricGapText, "비율 총합 평균 산술 기하 차이 1.61")
    }

    func testRatioTotalMeanArithmeticGeometricGapTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanArithmeticGeometricGapText, "비율 총합 평균 산술 기하 차이 2.24")
    }
}
