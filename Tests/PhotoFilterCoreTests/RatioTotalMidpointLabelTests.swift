import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMidpointLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMidpointText() {
        XCTAssertEqual(makeModel().ratioTotalMidpointText, "비율 총합 중간값 66.01")
    }

    func testRatioTotalMidpointTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMidpointText, "비율 총합 중간값 48.91")
    }

    func testRatioTotalMidpointTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMidpointText, "비율 총합 중간값 66.01")
    }
}
