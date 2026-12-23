import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalArithmeticHarmonicGapLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalArithmeticHarmonicGapText() {
        XCTAssertEqual(makeModel().ratioTotalArithmeticHarmonicGapText, "비율 총합 산술 조화 차이 22.21")
    }

    func testRatioTotalArithmeticHarmonicGapTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalArithmeticHarmonicGapText, "비율 총합 산술 조화 차이 16.20")
    }

    func testRatioTotalArithmeticHarmonicGapTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalArithmeticHarmonicGapText, "비율 총합 산술 조화 차이 22.21")
    }
}
