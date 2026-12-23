import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioSumTotalLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioSumTotalText() {
        XCTAssertEqual(makeModel().ratioSumTotalText, "비율 합 총합 104.31")
    }

    func testRatioSumTotalTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioSumTotalText, "비율 합 총합 77.07")
    }

    func testRatioSumTotalTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioSumTotalText, "비율 합 총합 104.31")
    }
}
