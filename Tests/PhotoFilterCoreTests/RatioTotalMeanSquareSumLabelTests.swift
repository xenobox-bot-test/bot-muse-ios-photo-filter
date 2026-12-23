import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanSquareSumLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanSquareSumText() {
        XCTAssertEqual(makeModel().ratioTotalMeanSquareSumText, "비율 총합 평균 제곱합 7742.97")
    }

    func testRatioTotalMeanSquareSumTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanSquareSumText, "비율 총합 평균 제곱합 4255.05")
    }

    func testRatioTotalMeanSquareSumTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanSquareSumText, "비율 총합 평균 제곱합 7742.97")
    }
}
