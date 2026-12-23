import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalSquareSumLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalSquareSumText() {
        XCTAssertEqual(makeModel().ratioTotalSquareSumText, "비율 총합 제곱합 11648.48")
    }

    func testRatioTotalSquareSumTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalSquareSumText, "비율 총합 제곱합 6370.28")
    }

    func testRatioTotalSquareSumTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalSquareSumText, "비율 총합 제곱합 11648.48")
    }
}
