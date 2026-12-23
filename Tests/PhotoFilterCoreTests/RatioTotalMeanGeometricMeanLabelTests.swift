import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanGeometricMeanLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanGeometricMeanText() {
        XCTAssertEqual(makeModel().ratioTotalMeanGeometricMeanText, "비율 총합 평균 기하 평균 57.82")
    }

    func testRatioTotalMeanGeometricMeanTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanGeometricMeanText, "비율 총합 평균 기하 평균 42.97")
    }

    func testRatioTotalMeanGeometricMeanTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanGeometricMeanText, "비율 총합 평균 기하 평균 57.82")
    }
}
