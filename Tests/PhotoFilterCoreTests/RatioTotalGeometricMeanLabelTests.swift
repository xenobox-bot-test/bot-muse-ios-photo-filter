import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalGeometricMeanLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalGeometricMeanText() {
        XCTAssertEqual(makeModel().ratioTotalGeometricMeanText, "비율 총합 기하 평균 53.77")
    }

    func testRatioTotalGeometricMeanTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalGeometricMeanText, "비율 총합 기하 평균 40.00")
    }

    func testRatioTotalGeometricMeanTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalGeometricMeanText, "비율 총합 기하 평균 53.77")
    }
}
