import CoreImage
import XCTest
@testable import PhotoFilterCore

@MainActor
final class RatioTotalMeanMidpointLabelTests: XCTestCase {
    private func makeModel() -> PhotoEditorModel {
        PhotoEditorModel(original: CIImage(color: .red).cropped(to: CGRect(x: 0, y: 0, width: 40, height: 20)))
    }

    func testDefaultRatioTotalMeanMidpointText() {
        XCTAssertEqual(makeModel().ratioTotalMeanMidpointText, "비율 총합 평균 중간값 60.06")
    }

    func testRatioTotalMeanMidpointTextAfterCenterSquareCrop() {
        let model = makeModel()
        model.cropToCenterSquare()
        XCTAssertEqual(model.ratioTotalMeanMidpointText, "비율 총합 평균 중간값 44.57")
    }

    func testRatioTotalMeanMidpointTextAfterRotation() {
        let model = makeModel()
        model.rotate()
        XCTAssertEqual(model.ratioTotalMeanMidpointText, "비율 총합 평균 중간값 60.06")
    }
}
