import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanAbsoluteDeviationLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanAbsoluteDeviationText() {
        XCTAssertEqual(makeModel().ratioTotalMeanAbsoluteDeviationText, "비율 총합 평균 평균 절대 편차 16.26")
    }

    func testRatioTotalMeanAbsoluteDeviationTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanAbsoluteDeviationText, "비율 총합 평균 평균 절대 편차 11.86")
    }

    func testRatioTotalMeanAbsoluteDeviationTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanAbsoluteDeviationText, "비율 총합 평균 평균 절대 편차 16.26")
    }
}
