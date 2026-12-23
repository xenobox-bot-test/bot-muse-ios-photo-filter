import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanHalfRangeLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanHalfRangeText() {
        XCTAssertEqual(makeModel().ratioTotalMeanHalfRangeText, "비율 총합 평균 반범위 16.26")
    }

    func testRatioTotalMeanHalfRangeTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanHalfRangeText, "비율 총합 평균 반범위 11.86")
    }

    func testRatioTotalMeanHalfRangeTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanHalfRangeText, "비율 총합 평균 반범위 16.26")
    }
}
