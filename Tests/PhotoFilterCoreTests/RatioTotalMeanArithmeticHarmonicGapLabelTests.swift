import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanArithmeticHarmonicGapLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanArithmeticHarmonicGapText() {
        XCTAssertEqual(makeModel().ratioTotalMeanArithmeticHarmonicGapText, "비율 총합 평균 산술 조화 차이 4.40")
    }

    func testRatioTotalMeanArithmeticHarmonicGapTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanArithmeticHarmonicGapText, "비율 총합 평균 산술 조화 차이 3.16")
    }

    func testRatioTotalMeanArithmeticHarmonicGapTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanArithmeticHarmonicGapText, "비율 총합 평균 산술 조화 차이 4.40")
    }
}
