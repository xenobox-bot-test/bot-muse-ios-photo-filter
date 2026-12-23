import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalRelativeRangeLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalRelativeRangeText() {
        XCTAssertEqual(makeModel().ratioTotalRelativeRangeText, "비율 총합 상대 범위 116.0%")
    }

    func testRatioTotalRelativeRangeTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalRelativeRangeText, "비율 총합 상대 범위 115.1%")
    }

    func testRatioTotalRelativeRangeTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalRelativeRangeText, "비율 총합 상대 범위 116.0%")
    }
}
