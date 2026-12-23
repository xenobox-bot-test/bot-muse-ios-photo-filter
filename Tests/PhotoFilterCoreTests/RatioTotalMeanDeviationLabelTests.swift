import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanDeviationLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanDeviationText() {
        XCTAssertEqual(makeModel().ratioTotalMeanDeviationText, "비율 총합 평균 표준편차 16.26")
    }

    func testRatioTotalMeanDeviationTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanDeviationText, "비율 총합 평균 표준편차 11.86")
    }

    func testRatioTotalMeanDeviationTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanDeviationText, "비율 총합 평균 표준편차 16.26")
    }
}
