import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalHalfRangeLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalHalfRangeText() {
        XCTAssertEqual(makeModel().ratioTotalHalfRangeText, "비율 총합 반범위 38.29")
    }

    func testRatioTotalHalfRangeTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalHalfRangeText, "비율 총합 반범위 28.15")
    }

    func testRatioTotalHalfRangeTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalHalfRangeText, "비율 총합 반범위 38.29")
    }
}
