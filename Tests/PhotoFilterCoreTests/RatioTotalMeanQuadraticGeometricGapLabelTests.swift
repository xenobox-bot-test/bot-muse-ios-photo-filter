import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanQuadraticGeometricGapLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanQuadraticGeometricGapText() {
        XCTAssertEqual(makeModel().ratioTotalMeanQuadraticGeometricGapText, "비율 총합 평균 이차 기하 차이 4.40")
    }

    func testRatioTotalMeanQuadraticGeometricGapTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanQuadraticGeometricGapText, "비율 총합 평균 이차 기하 차이 3.16")
    }

    func testRatioTotalMeanQuadraticGeometricGapTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanQuadraticGeometricGapText, "비율 총합 평균 이차 기하 차이 4.40")
    }
}
