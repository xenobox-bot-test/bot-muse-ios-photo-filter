import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanQuadraticArithmeticGapLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanQuadraticArithmeticGapText() {
        XCTAssertEqual(makeModel().ratioTotalMeanQuadraticArithmeticGapText, "비율 총합 평균 이차 산술 차이 2.16")
    }

    func testRatioTotalMeanQuadraticArithmeticGapTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanQuadraticArithmeticGapText, "비율 총합 평균 이차 산술 차이 1.55")
    }

    func testRatioTotalMeanQuadraticArithmeticGapTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanQuadraticArithmeticGapText, "비율 총합 평균 이차 산술 차이 2.16")
    }
}
