import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalQuadraticArithmeticGapLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalQuadraticArithmeticGapText() {
        XCTAssertEqual(makeModel().ratioTotalQuadraticArithmeticGapText, "비율 총합 이차 산술 차이 10.30")
    }

    func testRatioTotalQuadraticArithmeticGapTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalQuadraticArithmeticGapText, "비율 총합 이차 산술 차이 7.52")
    }

    func testRatioTotalQuadraticArithmeticGapTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalQuadraticArithmeticGapText, "비율 총합 이차 산술 차이 10.30")
    }
}
