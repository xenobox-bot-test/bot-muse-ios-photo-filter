import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanQuadraticHarmonicGapLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanQuadraticHarmonicGapText() {
        XCTAssertEqual(makeModel().ratioTotalMeanQuadraticHarmonicGapText, "비율 총합 평균 이차 조화 차이 6.56")
    }

    func testRatioTotalMeanQuadraticHarmonicGapTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanQuadraticHarmonicGapText, "비율 총합 평균 이차 조화 차이 4.71")
    }

    func testRatioTotalMeanQuadraticHarmonicGapTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanQuadraticHarmonicGapText, "비율 총합 평균 이차 조화 차이 6.56")
    }
}
