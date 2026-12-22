import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class LongSideRatioAverageLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultLongSideRatioAverageText() {
        XCTAssertEqual(makeModel().longSideRatioAverageText, "긴 변 비율 평균 1.08")
    }

    func testLongSideRatioAverageTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.longSideRatioAverageText, "긴 변 비율 평균 0.65")
    }

    func testLongSideRatioAverageTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.longSideRatioAverageText, "긴 변 비율 평균 1.08")
    }
}
