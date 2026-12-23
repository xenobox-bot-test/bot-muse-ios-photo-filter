import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanProductLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanProductText() {
        XCTAssertEqual(makeModel().ratioTotalMeanProductText, "비율 총합 평균 곱 3342.93")
    }

    func testRatioTotalMeanProductTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanProductText, "비율 총합 평균 곱 1846.03")
    }

    func testRatioTotalMeanProductTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanProductText, "비율 총합 평균 곱 3342.93")
    }
}
