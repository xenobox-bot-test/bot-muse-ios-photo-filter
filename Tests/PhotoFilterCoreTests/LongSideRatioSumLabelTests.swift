import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LongSideRatioSumLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultLongSideRatioSumText() {
        XCTAssertEqual(makeModel().longSideRatioSumText, "긴 변 비율 합 3.23")
    }

    func testLongSideRatioSumTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.longSideRatioSumText, "긴 변 비율 합 1.96")
    }

    func testLongSideRatioSumTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.longSideRatioSumText, "긴 변 비율 합 3.23")
    }
}
