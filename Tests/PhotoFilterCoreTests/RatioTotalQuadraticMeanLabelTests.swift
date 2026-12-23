import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalQuadraticMeanLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalQuadraticMeanText() {
        XCTAssertEqual(makeModel().ratioTotalQuadraticMeanText, "비율 총합 이차 평균 76.32")
    }

    func testRatioTotalQuadraticMeanTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalQuadraticMeanText, "비율 총합 이차 평균 56.44")
    }

    func testRatioTotalQuadraticMeanTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalQuadraticMeanText, "비율 총합 이차 평균 76.32")
    }
}
