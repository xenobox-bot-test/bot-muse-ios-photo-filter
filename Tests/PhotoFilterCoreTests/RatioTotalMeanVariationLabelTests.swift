import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanVariationLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanVariationText() {
        XCTAssertEqual(makeModel().ratioTotalMeanVariationText, "비율 총합 평균 변동 계수 27.1%")
    }

    func testRatioTotalMeanVariationTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanVariationText, "비율 총합 평균 변동 계수 26.6%")
    }

    func testRatioTotalMeanVariationTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanVariationText, "비율 총합 평균 변동 계수 27.1%")
    }
}
