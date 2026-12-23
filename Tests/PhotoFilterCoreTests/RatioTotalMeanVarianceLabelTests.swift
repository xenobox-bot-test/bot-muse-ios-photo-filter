import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanVarianceLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanVarianceText() {
        XCTAssertEqual(makeModel().ratioTotalMeanVarianceText, "비율 총합 평균 분산 264.28")
    }

    func testRatioTotalMeanVarianceTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanVarianceText, "비율 총합 평균 분산 140.75")
    }

    func testRatioTotalMeanVarianceTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanVarianceText, "비율 총합 평균 분산 264.28")
    }
}
