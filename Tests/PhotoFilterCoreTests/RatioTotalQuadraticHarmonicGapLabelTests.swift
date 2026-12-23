import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalQuadraticHarmonicGapLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalQuadraticHarmonicGapText() {
        XCTAssertEqual(makeModel().ratioTotalQuadraticHarmonicGapText, "비율 총합 이차 조화 차이 32.51")
    }

    func testRatioTotalQuadraticHarmonicGapTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalQuadraticHarmonicGapText, "비율 총합 이차 조화 차이 23.73")
    }

    func testRatioTotalQuadraticHarmonicGapTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalQuadraticHarmonicGapText, "비율 총합 이차 조화 차이 32.51")
    }
}
