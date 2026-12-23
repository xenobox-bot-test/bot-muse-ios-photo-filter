import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanQuadraticMeanLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanQuadraticMeanText() {
        XCTAssertEqual(makeModel().ratioTotalMeanQuadraticMeanText, "비율 총합 평균 이차 평균 62.22")
    }

    func testRatioTotalMeanQuadraticMeanTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanQuadraticMeanText, "비율 총합 평균 이차 평균 46.13")
    }

    func testRatioTotalMeanQuadraticMeanTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanQuadraticMeanText, "비율 총합 평균 이차 평균 62.22")
    }
}
