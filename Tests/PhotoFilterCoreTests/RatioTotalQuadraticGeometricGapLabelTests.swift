import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalQuadraticGeometricGapLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalQuadraticGeometricGapText() {
        XCTAssertEqual(makeModel().ratioTotalQuadraticGeometricGapText, "비율 총합 이차 기하 차이 22.54")
    }

    func testRatioTotalQuadraticGeometricGapTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalQuadraticGeometricGapText, "비율 총합 이차 기하 차이 16.44")
    }

    func testRatioTotalQuadraticGeometricGapTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalQuadraticGeometricGapText, "비율 총합 이차 기하 차이 22.54")
    }
}
