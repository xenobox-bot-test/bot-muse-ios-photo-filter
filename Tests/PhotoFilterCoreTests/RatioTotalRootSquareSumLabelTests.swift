import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalRootSquareSumLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalRootSquareSumText() {
        XCTAssertEqual(makeModel().ratioTotalRootSquareSumText, "비율 총합 제곱근 제곱합 107.93")
    }

    func testRatioTotalRootSquareSumTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalRootSquareSumText, "비율 총합 제곱근 제곱합 79.81")
    }

    func testRatioTotalRootSquareSumTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalRootSquareSumText, "비율 총합 제곱근 제곱합 107.93")
    }
}
