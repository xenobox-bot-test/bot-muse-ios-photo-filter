import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalVarianceLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalVarianceText() {
        XCTAssertEqual(makeModel().ratioTotalVarianceText, "비율 총합 분산 1466.29")
    }

    func testRatioTotalVarianceTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalVarianceText, "비율 총합 분산 792.60")
    }

    func testRatioTotalVarianceTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalVarianceText, "비율 총합 분산 1466.29")
    }
}
