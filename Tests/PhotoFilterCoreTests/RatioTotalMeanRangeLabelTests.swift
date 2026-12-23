import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanRangeLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanRangeText() {
        XCTAssertEqual(makeModel().ratioTotalMeanRangeText, "비율 총합 평균 범위 43.80-76.32")
    }

    func testRatioTotalMeanRangeTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanRangeText, "비율 총합 평균 범위 32.71-56.44")
    }

    func testRatioTotalMeanRangeTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanRangeText, "비율 총합 평균 범위 43.80-76.32")
    }
}
