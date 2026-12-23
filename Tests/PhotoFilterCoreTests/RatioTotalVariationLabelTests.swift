import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalVariationLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalVariationText() {
        XCTAssertEqual(makeModel().ratioTotalVariationText, "비율 총합 변동 계수 58.0%")
    }

    func testRatioTotalVariationTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalVariationText, "비율 총합 변동 계수 57.6%")
    }

    func testRatioTotalVariationTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalVariationText, "비율 총합 변동 계수 58.0%")
    }
}
