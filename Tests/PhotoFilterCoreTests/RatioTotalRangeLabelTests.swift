import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalRangeLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalRangeText() {
        XCTAssertEqual(makeModel().ratioTotalRangeText, "비율 총합 범위 27.72-104.31")
    }

    func testRatioTotalRangeTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalRangeText, "비율 총합 범위 20.76-77.07")
    }

    func testRatioTotalRangeTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalRangeText, "비율 총합 범위 27.72-104.31")
    }
}
