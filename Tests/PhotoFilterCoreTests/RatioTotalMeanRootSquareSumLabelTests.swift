import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanRootSquareSumLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanRootSquareSumText() {
        XCTAssertEqual(makeModel().ratioTotalMeanRootSquareSumText, "비율 총합 평균 제곱근 제곱합 87.99")
    }

    func testRatioTotalMeanRootSquareSumTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanRootSquareSumText, "비율 총합 평균 제곱근 제곱합 65.23")
    }

    func testRatioTotalMeanRootSquareSumTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanRootSquareSumText, "비율 총합 평균 제곱근 제곱합 87.99")
    }
}
