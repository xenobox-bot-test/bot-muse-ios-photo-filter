import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanGeometricHarmonicGapLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanGeometricHarmonicGapText() {
        XCTAssertEqual(makeModel().ratioTotalMeanGeometricHarmonicGapText, "비율 총합 평균 기하 조화 차이 2.16")
    }

    func testRatioTotalMeanGeometricHarmonicGapTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanGeometricHarmonicGapText, "비율 총합 평균 기하 조화 차이 1.55")
    }

    func testRatioTotalMeanGeometricHarmonicGapTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanGeometricHarmonicGapText, "비율 총합 평균 기하 조화 차이 2.16")
    }
}
