import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioAverageTotalLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioAverageTotalText() {
        XCTAssertEqual(makeModel().ratioAverageTotalText, "비율 평균 총합 27.72")
    }

    func testRatioAverageTotalTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioAverageTotalText, "비율 평균 총합 20.76")
    }

    func testRatioAverageTotalTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioAverageTotalText, "비율 평균 총합 27.72")
    }
}
