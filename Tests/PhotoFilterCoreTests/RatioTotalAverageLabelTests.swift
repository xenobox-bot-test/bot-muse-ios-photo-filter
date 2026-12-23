import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalAverageLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalAverageText() {
        XCTAssertEqual(makeModel().ratioTotalAverageText, "비율 총합 평균 66.01")
    }

    func testRatioTotalAverageTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalAverageText, "비율 총합 평균 48.91")
    }

    func testRatioTotalAverageTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalAverageText, "비율 총합 평균 66.01")
    }
}
