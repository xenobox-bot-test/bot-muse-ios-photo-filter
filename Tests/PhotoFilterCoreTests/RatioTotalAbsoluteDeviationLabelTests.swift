import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalAbsoluteDeviationLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalAbsoluteDeviationText() {
        XCTAssertEqual(makeModel().ratioTotalAbsoluteDeviationText, "비율 총합 평균 절대 편차 38.29")
    }

    func testRatioTotalAbsoluteDeviationTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalAbsoluteDeviationText, "비율 총합 평균 절대 편차 28.15")
    }

    func testRatioTotalAbsoluteDeviationTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalAbsoluteDeviationText, "비율 총합 평균 절대 편차 38.29")
    }
}
