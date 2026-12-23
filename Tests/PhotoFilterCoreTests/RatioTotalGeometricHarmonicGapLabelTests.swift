import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalGeometricHarmonicGapLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalGeometricHarmonicGapText() {
        XCTAssertEqual(makeModel().ratioTotalGeometricHarmonicGapText, "비율 총합 기하 조화 차이 9.97")
    }

    func testRatioTotalGeometricHarmonicGapTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalGeometricHarmonicGapText, "비율 총합 기하 조화 차이 7.29")
    }

    func testRatioTotalGeometricHarmonicGapTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalGeometricHarmonicGapText, "비율 총합 기하 조화 차이 9.97")
    }
}
