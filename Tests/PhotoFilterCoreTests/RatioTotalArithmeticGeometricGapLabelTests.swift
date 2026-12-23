import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalArithmeticGeometricGapLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalArithmeticGeometricGapText() {
        XCTAssertEqual(makeModel().ratioTotalArithmeticGeometricGapText, "비율 총합 산술 기하 차이 12.24")
    }

    func testRatioTotalArithmeticGeometricGapTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalArithmeticGeometricGapText, "비율 총합 산술 기하 차이 8.91")
    }

    func testRatioTotalArithmeticGeometricGapTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalArithmeticGeometricGapText, "비율 총합 산술 기하 차이 12.24")
    }
}
