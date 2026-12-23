import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalProductLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalProductText() {
        XCTAssertEqual(makeModel().ratioTotalProductText, "비율 총합 곱 2891.67")
    }

    func testRatioTotalProductTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalProductText, "비율 총합 곱 1599.94")
    }

    func testRatioTotalProductTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalProductText, "비율 총합 곱 2891.67")
    }
}
