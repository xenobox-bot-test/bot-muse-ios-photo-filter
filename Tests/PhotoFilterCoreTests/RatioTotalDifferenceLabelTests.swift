import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalDifferenceLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalDifferenceText() {
        XCTAssertEqual(makeModel().ratioTotalDifferenceText, "비율 총합 차이 76.59")
    }

    func testRatioTotalDifferenceTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalDifferenceText, "비율 총합 차이 56.31")
    }

    func testRatioTotalDifferenceTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalDifferenceText, "비율 총합 차이 76.59")
    }
}
